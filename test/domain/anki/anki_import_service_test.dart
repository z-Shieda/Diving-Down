import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/anki/anki_collection.dart';
import 'package:diving_down/domain/anki/anki_import_service.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const kana = AnkiNoteType(id: 1, name: 'Kana', fields: ['Kana', 'Romaji', 'Mnemonic', 'Audio'], isCloze: false);
const basic = AnkiNoteType(id: 2, name: 'Basic', fields: ['Front', 'Back'], isCloze: false);
const cloze = AnkiNoteType(id: 3, name: 'Cloze', fields: ['Text', 'Extra'], isCloze: true);

AnkiNote note(
  int id,
  AnkiNoteType type,
  List<String> fields, {
  int deckId = 10,
  String deckName = 'Deck',
  bool isCloze = false,
  List<AnkiReview> reviews = const [],
}) =>
    AnkiNote(
      id: id,
      noteTypeId: type.id,
      fields: fields,
      deckId: deckId,
      deckName: deckName,
      isCloze: isCloze || type.isCloze,
      reviews: reviews,
    );

Matcher throwsImportReason(ImportReason reason) => throwsA(isA<RuleError>()
    .having((e) => e.code, 'code', RuleCode.invalidImport)
    .having((e) => e.importReason, 'importReason', reason));

void main() {
  late AppDatabase db;
  late AnkiImportService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    service = AnkiImportService(db);
  });

  test('MAP-01 prévia traz campos e exemplo', () {
    final previews = service.preview(AnkiCollection(noteTypes: const [
      kana,
      basic,
      cloze,
    ], notes: [
      note(100, cloze, ['{{c1::x}}', '']),
      note(101, kana, ['{{c1::lacuna}}', 'x', '', ''], isCloze: true),
      note(102, kana, ['<b>あ</b>', 'a', '<u>A</u>&nbsp;ple<br>two', '[sound:a.mp3]']),
      note(103, kana, ['い', 'i', '', '']),
      note(104, basic, ['Front text', 'Back text']),
    ]));

    expect(previews.map((p) => (p.noteTypeId, p.name)), [(1, 'Kana'), (2, 'Basic')]);
    expect(previews[0].fields.map((f) => (f.name, f.example)), [
      ('Kana', 'あ'),
      ('Romaji', 'a'),
      ('Mnemonic', 'A ple\ntwo'),
      ('Audio', ''),
    ]);
    expect(previews[1].fields.map((f) => (f.name, f.example)), [
      ('Front', 'Front text'),
      ('Back', 'Back text'),
    ]);
  });

  test('MAP-02 prévia sugere 1º, 2º e 3º campos', () {
    final preview = service.preview(AnkiCollection(noteTypes: const [kana], notes: [
      note(100, kana, ['あ', 'a', 'm', 's']),
    ])).single;

    expect(preview.suggested.front, 0);
    expect(preview.suggested.back, 1);
    expect(preview.suggested.reading, 2);
  });

  test('MAP-02 tipo com 2 campos não sugere Leitura', () {
    final preview = service.preview(AnkiCollection(noteTypes: const [basic], notes: [
      note(100, basic, ['f', 'b']),
    ])).single;

    expect(preview.suggested.front, 0);
    expect(preview.suggested.back, 1);
    expect(preview.suggested.reading, isNull);
  });

  test('ANKI-06 prévia recusa arquivo sem cartões', () {
    const noNotes = AnkiCollection(noteTypes: [], notes: []);
    final onlyCloze = AnkiCollection(noteTypes: const [cloze], notes: [
      note(100, cloze, ['{{c1::x}}', '']),
    ]);
    final onlyEmpty = AnkiCollection(noteTypes: const [basic], notes: [
      note(100, basic, ['[sound:a.mp3]', '<img src="b.png">&nbsp;']),
    ]);

    for (final collection in [noNotes, onlyCloze, onlyEmpty]) {
      expect(
        () => service.preview(collection),
        throwsA(isA<RuleError>()
            .having((e) => e.importReason, 'importReason', ImportReason.apkgNoCards)
            .having((e) => e.reason, 'reason', 'nenhum cartão para importar')),
      );
    }
  });
}
