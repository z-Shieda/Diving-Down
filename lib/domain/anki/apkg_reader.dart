import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sqlite3/sqlite3.dart';

import '../rule_error.dart';
import 'anki_collection.dart';

/// Lê um `.apkg` para [AnkiCollection], sem tocar no banco do app (ANKI-02, ANKI-05).
///
/// Só as entradas `collection.*` são descomprimidas: a mídia nunca é lida.
abstract final class ApkgReader {
  static const _latestSchema = 18;
  static const _legacySchema = 11;

  static AnkiCollection read(Uint8List bytes) {
    final archive = _openZip(bytes);
    // A ordem importa: no formato atual, `collection.anki2` é só um aviso.
    final latest = archive.find('collection.anki21b');
    if (latest != null) return _readDatabase(_decompress(_entryBytes(latest)), _readLatest);
    final legacy = archive.find('collection.anki21') ?? archive.find('collection.anki2');
    if (legacy != null) return _readDatabase(_entryBytes(legacy), _readLegacy);
    throw const RuleError.invalidImport(ImportReason.apkgNoDatabase, 'o pacote não tem um banco do Anki');
  }

  static Archive _openZip(Uint8List bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes, throwOnError: true);
    } catch (_) {
      throw const RuleError.invalidImport(ImportReason.apkgNotZip, 'o arquivo não é um pacote do Anki');
    }
  }

  static Uint8List _entryBytes(ArchiveFile entry) {
    try {
      return entry.readBytes() ?? (throw const FormatException());
    } catch (_) {
      throw _corrupted;
    }
  }

  static Uint8List _decompress(Uint8List frame) {
    try {
      return ZstdDecoder().decodeBytes(frame, throwOnError: true);
    } catch (_) {
      throw const RuleError.invalidImport(
          ImportReason.apkgBadCompression, 'o banco do Anki não pôde ser descomprimido');
    }
  }

  /// O banco precisa de um arquivo para o `sqlite3`; o temporário sai mesmo em erro.
  static AnkiCollection _readDatabase(Uint8List database, AnkiCollection Function(Database) read) {
    final dir = Directory.systemTemp.createTempSync('anki_import_');
    try {
      final file = File('${dir.path}/collection.db')..writeAsBytesSync(database);
      Database? db;
      try {
        db = sqlite3.open(file.path, mode: OpenMode.readOnly);
        // Colunas como `decks.name` usam essa collation do Anki.
        db.createCollation(
          name: 'unicase',
          function: (a, b) => (a ?? '').toLowerCase().compareTo((b ?? '').toLowerCase()),
        );
        return read(db);
      } on RuleError {
        rethrow;
      } catch (_) {
        throw _corrupted;
      } finally {
        db?.close();
      }
    } finally {
      dir.deleteSync(recursive: true);
    }
  }

  static AnkiCollection _readLatest(Database db) {
    _checkVersion(db, _latestSchema);
    final fields = <int, List<String>>{};
    for (final row in db.select('SELECT ntid, name FROM fields ORDER BY ntid, ord')) {
      fields.putIfAbsent(row['ntid'] as int, () => []).add(row['name'] as String);
    }
    final noteTypes = [
      for (final row in db.select('SELECT id, name FROM notetypes'))
        AnkiNoteType(
          id: row['id'] as int,
          name: row['name'] as String,
          fields: fields[row['id'] as int] ?? const [],
        ),
    ];
    final decks = {
      for (final row in db.select('SELECT id, name FROM decks'))
        row['id'] as int: (row['name'] as String).replaceAll('\x1f', ' - '),
    };
    return _assemble(db, noteTypes, decks);
  }

  /// `collection.anki21` e `collection.anki2`: tipos de nota e decks em JSON no `col`.
  static AnkiCollection _readLegacy(Database db) {
    _checkVersion(db, _legacySchema);
    final col = db.select('SELECT models, decks FROM col').first;
    final models = jsonDecode(col['models'] as String) as Map<String, Object?>;
    final noteTypes = [
      for (final MapEntry(:key, :value) in models.entries)
        if (value case {'name': final String name, 'flds': final List<Object?> fields})
          AnkiNoteType(id: int.parse(key), name: name, fields: _legacyFields(fields))
        else
          throw _corrupted,
    ];
    final deckMap = jsonDecode(col['decks'] as String) as Map<String, Object?>;
    final decks = {
      for (final MapEntry(:key, :value) in deckMap.entries)
        int.parse(key): ((value as Map<String, Object?>)['name'] as String).replaceAll('::', ' - '),
    };
    return _assemble(db, noteTypes, decks);
  }

  static List<String> _legacyFields(List<Object?> fields) {
    final byOrd = [for (final f in fields) f as Map<String, Object?>]
      ..sort((a, b) => (a['ord'] as int).compareTo(b['ord'] as int));
    return [for (final f in byOrd) f['name'] as String];
  }

  static void _checkVersion(Database db, int newest) {
    final version = db.select('SELECT ver FROM col').first['ver'] as int;
    if (version > newest) {
      throw RuleError.invalidImport(
        ImportReason.apkgUnknownVersion,
        'versão do Anki desconhecida: $version',
        detail: '$version',
      );
    }
  }

  /// Junta notas, primeiro cartão e deck. Nota sem cartão não é importável.
  static AnkiCollection _assemble(Database db, List<AnkiNoteType> noteTypes, Map<int, String> decks) {
    final deckByNote = <int, int>{};
    for (final row in db.select('SELECT nid, did FROM cards ORDER BY nid, ord, id')) {
      deckByNote.putIfAbsent(row['nid'] as int, () => row['did'] as int);
    }

    final typeIds = noteTypes.map((t) => t.id).toSet();
    final notes = <AnkiNote>[];
    for (final row in db.select('SELECT id, mid, flds FROM notes ORDER BY id')) {
      final deckId = deckByNote[row['id'] as int];
      if (deckId == null) continue;
      final deckName = decks[deckId];
      final noteTypeId = row['mid'] as int;
      if (deckName == null || !typeIds.contains(noteTypeId)) throw _corrupted;
      notes.add(AnkiNote(
        id: row['id'] as int,
        noteTypeId: noteTypeId,
        fields: (row['flds'] as String).split('\x1f'),
        deckId: deckId,
        deckName: deckName,
      ));
    }

    final used = notes.map((n) => n.noteTypeId).toSet();
    return AnkiCollection(
      noteTypes: noteTypes.where((t) => used.contains(t.id)).toList(),
      notes: notes,
    );
  }

  static const _corrupted = RuleError.invalidImport(ImportReason.apkgCorrupted, 'o banco do Anki está corrompido');
}
