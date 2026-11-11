import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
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
  static final _clozeMark = RegExp(r'\{\{c\d+::');

  /// O arquivo escolhido em "Importar" é um pacote do Anki (ANKI-01).
  static bool isApkg(String fileName) => fileName.toLowerCase().endsWith('.apkg');

  /// [read] fora da thread da tela, para ela não travar (IMP-02).
  static Future<AnkiCollection> readInIsolate(Uint8List bytes) => Isolate.run(() => read(bytes));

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
      for (final row in db.select('SELECT id, name, config FROM notetypes'))
        AnkiNoteType(
          id: row['id'] as int,
          name: row['name'] as String,
          fields: fields[row['id'] as int] ?? const [],
          isCloze: _isClozeConfig(row['config'] as Uint8List),
        ),
    ];
    final decks = {
      for (final row in db.select('SELECT id, name FROM decks'))
        row['id'] as int: (row['name'] as String).replaceAll('\x1f', ' - '),
    };
    return _assemble(db, noteTypes, decks);
  }

  /// `notetypes.config` é protobuf: `kind` vem primeiro quando não é o padrão,
  /// então cloze começa com `08 01`.
  static bool _isClozeConfig(Uint8List config) => config.length >= 2 && config[0] == 0x08 && config[1] == 0x01;

  /// `collection.anki21` e `collection.anki2`: tipos de nota e decks em JSON no `col`.
  static AnkiCollection _readLegacy(Database db) {
    _checkVersion(db, _legacySchema);
    final col = db.select('SELECT models, decks FROM col').first;
    final models = jsonDecode(col['models'] as String) as Map<String, Object?>;
    final noteTypes = [
      for (final MapEntry(:key, :value) in models.entries)
        if (value case {'name': final String name, 'flds': final List<Object?> fields, 'type': final int type})
          AnkiNoteType(id: int.parse(key), name: name, fields: _legacyFields(fields), isCloze: type == 1)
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
    // Vale o cartão de menor `ord` (CONT-07, HIS-04).
    final firstCard = <int, ({int id, int deckId})>{};
    for (final row in db.select('SELECT id, nid, did, odid FROM cards ORDER BY nid, ord, id')) {
      // SUB-06: em deck filtrado, `odid` guarda o deck de origem.
      final originalDeck = row['odid'] as int;
      firstCard.putIfAbsent(
        row['nid'] as int,
        () => (id: row['id'] as int, deckId: originalDeck != 0 ? originalDeck : row['did'] as int),
      );
    }
    final reviewsByCard = <int, List<AnkiReview>>{};
    for (final row in db.select('SELECT id, cid, ease, type FROM revlog ORDER BY id')) {
      reviewsByCard.putIfAbsent(row['cid'] as int, () => []).add(
            AnkiReview(id: row['id'] as int, ease: row['ease'] as int, type: row['type'] as int),
          );
    }

    final types = {for (final t in noteTypes) t.id: t};
    final notes = <AnkiNote>[];
    for (final row in db.select('SELECT id, mid, flds FROM notes ORDER BY id')) {
      final card = firstCard[row['id'] as int];
      if (card == null) continue;
      final deckName = decks[card.deckId];
      final type = types[row['mid'] as int];
      if (deckName == null || type == null) throw _corrupted;
      final fields = (row['flds'] as String).split('\x1f');
      notes.add(AnkiNote(
        id: row['id'] as int,
        noteTypeId: type.id,
        fields: fields,
        deckId: card.deckId,
        deckName: deckName,
        isCloze: type.isCloze || fields.any(_clozeMark.hasMatch),
        reviews: reviewsByCard[card.id] ?? const [],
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
