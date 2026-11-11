import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sqlite3/sqlite3.dart';

/// Gera `.apkg` sintéticos nos três formatos do design.md.
enum ApkgFormat { latest, anki21, anki2 }

class ApkgNoteType {
  const ApkgNoteType(this.id, this.name, this.fields, {this.cloze = false});
  final int id;
  final String name;
  final List<String> fields;
  final bool cloze;
}

class ApkgDeck {
  const ApkgDeck(this.id, this.path);
  final int id;
  final List<String> path;
}

class ApkgNote {
  const ApkgNote(this.id, this.noteTypeId, this.fields);
  final int id;
  final int noteTypeId;
  final List<String> fields;
}

class ApkgCard {
  const ApkgCard(this.id, this.noteId, this.deckId, {this.ord = 0, this.originalDeckId = 0});
  final int id;
  final int noteId;
  final int deckId;
  final int ord;

  /// `odid`: deck de origem de um cartão que está em deck filtrado; 0 fora disso.
  final int originalDeckId;
}

class ApkgReview {
  const ApkgReview(this.id, this.cardId, this.ease, {this.type = 1});
  final int id;
  final int cardId;
  final int ease;
  final int type;
}

class ApkgData {
  const ApkgData({
    required this.noteTypes,
    required this.decks,
    required this.notes,
    required this.cards,
    this.reviews = const [],
  });
  final List<ApkgNoteType> noteTypes;
  final List<ApkgDeck> decks;
  final List<ApkgNote> notes;
  final List<ApkgCard> cards;
  final List<ApkgReview> reviews;
}

/// O aviso que o Anki atual grava em `collection.anki2` para versões antigas.
const _warning = ApkgData(
  noteTypes: [ApkgNoteType(1, 'Aviso', ['Front', 'Back'])],
  decks: [ApkgDeck(1, ['Default'])],
  notes: [ApkgNote(1, 1, ['Please update to the latest Anki version', ''])],
  cards: [ApkgCard(1, 1, 1)],
);

Uint8List buildApkg(ApkgData data, ApkgFormat format, {int? version}) => switch (format) {
      ApkgFormat.latest => _corruptEntry(
          zipOf({
            'collection.anki2': legacyDatabase(_warning),
            'collection.anki21b': zstdWithoutSize(latestDatabase(data, version: version ?? 18)),
            'meta': const [0x08, 0x03],
            'media': zstdWithoutSize(const []),
            mediaEntry: List.filled(4096, 0x41),
          }),
          mediaEntry,
        ),
      ApkgFormat.anki21 => zipOf({
          'collection.anki2': legacyDatabase(_warning),
          'collection.anki21': legacyDatabase(data, version: version ?? 11),
          'media': utf8.encode('{}'),
        }),
      ApkgFormat.anki2 => zipOf({
          'collection.anki2': legacyDatabase(data, version: version ?? 11),
          'media': utf8.encode('{}'),
        }),
    };

/// Entrada de mídia do formato atual, com os dados comprimidos estragados.
const mediaEntry = '0';

Uint8List zipOf(Map<String, List<int>> entries) {
  final archive = Archive();
  entries.forEach((name, bytes) => archive.add(ArchiveFile.bytes(name, bytes)));
  return ZipEncoder().encodeBytes(archive);
}

/// Frame zstd igual ao do Anki: sem tamanho no cabeçalho, começando em
/// `28 b5 2f fd 00 58`. O `ZstdEncoder` sempre grava o tamanho, então o
/// cabeçalho dele é trocado; os blocos ficam como estão.
Uint8List zstdWithoutSize(List<int> data) {
  final frame = ZstdEncoder().encodeBytes(data);
  final descriptor = frame[4];
  final singleSegment = descriptor & 0x20 != 0;
  final sizeFlag = descriptor >> 6;
  final sizeBytes = sizeFlag == 0 ? (singleSegment ? 1 : 0) : 1 << sizeFlag;
  final blocks = 5 + (singleSegment ? 0 : 1) + sizeBytes;
  return Uint8List.fromList([...frame.sublist(0, 4), 0x00, 0x58, ...frame.sublist(blocks)]);
}

/// Banco de schema 18: tipos de nota e decks em tabelas, com a collation `unicase`.
Uint8List latestDatabase(ApkgData data, {int version = 18}) => _database((db) {
      db.createCollation(
        name: 'unicase',
        function: (a, b) => (a ?? '').toLowerCase().compareTo((b ?? '').toLowerCase()),
      );
      db.execute('''
        CREATE TABLE notetypes(id INTEGER PRIMARY KEY, name TEXT NOT NULL COLLATE unicase, config BLOB NOT NULL);
        CREATE UNIQUE INDEX idx_notetypes_name ON notetypes(name);
        CREATE TABLE fields(ntid INTEGER NOT NULL, ord INTEGER NOT NULL, name TEXT NOT NULL COLLATE unicase,
          config BLOB NOT NULL, PRIMARY KEY(ntid, ord)) WITHOUT ROWID;
        CREATE UNIQUE INDEX idx_fields_name_ntid ON fields(name, ntid);
        CREATE TABLE decks(id INTEGER PRIMARY KEY, name TEXT NOT NULL COLLATE unicase);
        CREATE UNIQUE INDEX idx_decks_name ON decks(name);
      ''');
      _createCommon(db, version, '', '');
      for (final type in data.noteTypes) {
        db.execute('INSERT INTO notetypes VALUES (?, ?, ?)', [
          type.id,
          type.name,
          Uint8List.fromList(type.cloze ? const [0x08, 0x01, 0x1a, 0x00] : const [0x1a, 0x00]),
        ]);
        for (final (ord, name) in type.fields.indexed.toList().reversed) {
          db.execute('INSERT INTO fields VALUES (?, ?, ?, ?)', [type.id, ord, name, Uint8List(0)]);
        }
      }
      // Linhas órfãs, como no arquivo real: o tipo de nota não existe.
      db.execute('INSERT INTO fields VALUES (?, ?, ?, ?)', [424242, 0, 'Órfão', Uint8List(0)]);
      for (final deck in data.decks) {
        db.execute('INSERT INTO decks VALUES (?, ?)', [deck.id, deck.path.join('\x1f')]);
      }
      _insertCommon(db, data);
    });

/// Banco de `collection.anki21` e `collection.anki2`: tipos de nota e decks em JSON.
///
/// [models] substitui o JSON dos tipos de nota.
Uint8List legacyDatabase(ApkgData data, {int version = 11, String? models}) => _database((db) {
      final modelMap = {
        for (final type in data.noteTypes)
          '${type.id}': {
            'id': type.id,
            'name': type.name,
            'type': type.cloze ? 1 : 0,
            'flds': [
              for (final (ord, name) in type.fields.indexed.toList().reversed) {'name': name, 'ord': ord},
            ],
          },
      };
      final decks = {
        for (final deck in data.decks) '${deck.id}': {'id': deck.id, 'name': deck.path.join('::')},
      };
      _createCommon(db, version, models ?? jsonEncode(modelMap), jsonEncode(decks));
      _insertCommon(db, data);
    });

void _createCommon(Database db, int version, String models, String decks) {
  db.execute('''
    CREATE TABLE col(id INTEGER PRIMARY KEY, ver INTEGER NOT NULL, models TEXT NOT NULL, decks TEXT NOT NULL);
    CREATE TABLE notes(id INTEGER PRIMARY KEY, mid INTEGER NOT NULL, flds TEXT NOT NULL);
    CREATE TABLE cards(id INTEGER PRIMARY KEY, nid INTEGER NOT NULL, did INTEGER NOT NULL, ord INTEGER NOT NULL, odid INTEGER NOT NULL);
    CREATE TABLE revlog(id INTEGER PRIMARY KEY, cid INTEGER NOT NULL, ease INTEGER NOT NULL, type INTEGER NOT NULL);
  ''');
  db.execute('INSERT INTO col VALUES (1, ?, ?, ?)', [version, models, decks]);
}

void _insertCommon(Database db, ApkgData data) {
  for (final note in data.notes) {
    db.execute('INSERT INTO notes VALUES (?, ?, ?)', [note.id, note.noteTypeId, note.fields.join('\x1f')]);
  }
  for (final card in data.cards) {
    db.execute('INSERT INTO cards VALUES (?, ?, ?, ?, ?)',
        [card.id, card.noteId, card.deckId, card.ord, card.originalDeckId]);
  }
  for (final review in data.reviews) {
    db.execute('INSERT INTO revlog VALUES (?, ?, ?, ?)', [review.id, review.cardId, review.ease, review.type]);
  }
}

Uint8List _database(void Function(Database db) fill) {
  final dir = Directory.systemTemp.createTempSync('apkg_fixture_');
  try {
    final file = File('${dir.path}/collection.db');
    final db = sqlite3.open(file.path);
    try {
      fill(db);
    } finally {
      db.close();
    }
    return file.readAsBytesSync();
  } finally {
    dir.deleteSync(recursive: true);
  }
}

/// Estraga os dados comprimidos de [name]: ler a entrada falha, e o zip continua válido.
Uint8List _corruptEntry(Uint8List zip, String name) {
  final bytes = ByteData.sublistView(zip);
  final nameBytes = utf8.encode(name);
  for (var at = 0; at + 30 < zip.length; at++) {
    if (bytes.getUint32(at, Endian.little) != 0x04034b50) continue;
    final nameLength = bytes.getUint16(at + 26, Endian.little);
    if (nameLength != nameBytes.length) continue;
    if (String.fromCharCodes(zip, at + 30, at + 30 + nameLength) != name) continue;
    final extra = bytes.getUint16(at + 28, Endian.little);
    final size = bytes.getUint32(at + 18, Endian.little);
    zip.fillRange(at + 30 + nameLength + extra, at + 30 + nameLength + extra + size, 0xFF);
    return zip;
  }
  throw StateError('entrada $name não encontrada');
}
