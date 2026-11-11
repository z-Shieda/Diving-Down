import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:diving_down/domain/anki/anki_collection.dart';
import 'package:diving_down/domain/anki/apkg_reader.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/apkg_fixture.dart';

const sample = ApkgData(
  noteTypes: [
    ApkgNoteType(1000, 'Kana', ['Kana', 'Romaji', 'Mnemonic']),
    ApkgNoteType(2000, 'Sem notas', ['X', 'Y']),
  ],
  decks: [
    ApkgDeck(1, ['Default']),
    ApkgDeck(10, ['Tofugu']),
    ApkgDeck(11, ['Tofugu', '1: Hiragana']),
    ApkgDeck(12, ['Tofugu', '2: Dakuten']),
  ],
  notes: [
    ApkgNote(1600000000000, 1000, ['あ', 'a', '<u>A</u>ple']),
    ApkgNote(1600000000001, 1000, ['が', 'ga', '']),
  ],
  cards: [
    ApkgCard(1700000000000, 1600000000000, 11),
    ApkgCard(1700000000001, 1600000000001, 12),
  ],
);

Matcher throwsImportReason(ImportReason reason) => throwsA(isA<RuleError>()
    .having((e) => e.code, 'code', RuleCode.invalidImport)
    .having((e) => e.importReason, 'importReason', reason));

/// Os mesmos dados têm de sair iguais de qualquer formato.
void expectSample(AnkiCollection collection) {
  expect(collection.noteTypes.map((t) => t.id), [1000]);
  expect(collection.noteTypes.single.name, 'Kana');
  expect(collection.noteTypes.single.fields, ['Kana', 'Romaji', 'Mnemonic']);

  expect(collection.notes.map((n) => n.id), [1600000000000, 1600000000001]);
  expect(collection.notes.map((n) => n.noteTypeId), [1000, 1000]);
  expect(collection.notes[0].fields, ['あ', 'a', '<u>A</u>ple']);
  expect(collection.notes[1].fields, ['が', 'ga', '']);
  expect(collection.notes.map((n) => n.deckId), [11, 12]);
  expect(collection.notes.map((n) => n.deckName), ['Tofugu - 1: Hiragana', 'Tofugu - 2: Dakuten']);
}

void main() {
  test('ANKI-02 lê collection.anki21b', () {
    expectSample(ApkgReader.read(buildApkg(sample, ApkgFormat.latest)));
  });

  test('ANKI-01 só nome terminado em .apkg é pacote do Anki', () {
    expect(ApkgReader.isApkg('All Decks.apkg'), isTrue);
    expect(ApkgReader.isApkg('DECK.APKG'), isTrue);
    expect(ApkgReader.isApkg('deck.json'), isFalse);
    expect(ApkgReader.isApkg('apkg.json'), isFalse);
    expect(ApkgReader.isApkg('apkg'), isFalse);
  });

  test('ANKI-02 leitura em isolate devolve a coleção', () async {
    expectSample(await ApkgReader.readInIsolate(buildApkg(sample, ApkgFormat.latest)));
  });

  test('ANKI-05 leitura em isolate mantém o motivo da recusa', () async {
    await expectLater(
      ApkgReader.readInIsolate(Uint8List.fromList('não é zip'.codeUnits)),
      throwsImportReason(ImportReason.apkgNotZip),
    );
  });

  test('ANKI-02 frame zstd do fixture não traz o tamanho', () {
    final apkg = buildApkg(sample, ApkgFormat.latest);
    final entry = ZipDecoder().decodeBytes(apkg, throwOnError: true).find('collection.anki21b')!;
    final frame = entry.readBytes()!;

    expect(frame.sublist(0, 6), [0x28, 0xb5, 0x2f, 0xfd, 0x00, 0x58]);
    expect(ZstdDecoder().uncompressedSize(frame), isNull);
  });

  test('ANKI-02 ignora a mídia sem descomprimir', () {
    final apkg = buildApkg(sample, ApkgFormat.latest);
    final media = ZipDecoder().decodeBytes(apkg, throwOnError: true).find(mediaEntry)!;

    expect(media.readBytes, throwsA(anything));
    expect(ApkgReader.read(apkg).notes, hasLength(2));
  });

  test('ANKI-03 lê collection.anki21', () {
    final apkg = buildApkg(sample, ApkgFormat.anki21);

    // Traz também o aviso em collection.anki2, que não pode ser lido.
    expect(ZipDecoder().decodeBytes(apkg, throwOnError: true).find('collection.anki2'), isNotNull);
    expectSample(ApkgReader.read(apkg));
  });

  test('ANKI-04 lê collection.anki2', () {
    expectSample(ApkgReader.read(buildApkg(sample, ApkgFormat.anki2)));
  });

  const clozeData = ApkgData(
    noteTypes: [
      ApkgNoteType(1000, 'Básico', ['Frente', 'Verso']),
      ApkgNoteType(3000, 'Cloze', ['Text', 'Extra'], cloze: true),
    ],
    decks: [ApkgDeck(1, ['Deck'])],
    notes: [
      ApkgNote(100, 1000, ['Comum', 'Verso']),
      ApkgNote(101, 3000, ['Sem lacuna no texto', '']),
      ApkgNote(102, 1000, ['Um {{c1::buraco}}', 'Verso']),
      ApkgNote(103, 1000, ['Outro {{c12::buraco}}', 'Verso']),
      ApkgNote(104, 1000, ['Só {chaves} e c1::', 'Verso']),
    ],
    cards: [ApkgCard(200, 100, 1), ApkgCard(201, 101, 1), ApkgCard(202, 102, 1), ApkgCard(203, 103, 1), ApkgCard(204, 104, 1)],
  );

  test('CONT-06 leitor marca tipo cloze por 08 01', () {
    final collection = ApkgReader.read(buildApkg(clozeData, ApkgFormat.latest));

    expect({for (final t in collection.noteTypes) t.id: t.isCloze}, {1000: false, 3000: true});
    expect(collection.notes.firstWhere((n) => n.id == 100).isCloze, isFalse);
    expect(collection.notes.firstWhere((n) => n.id == 101).isCloze, isTrue);
  });

  test('CONT-06 leitor marca tipo cloze por type 1 no JSON', () {
    for (final format in [ApkgFormat.anki21, ApkgFormat.anki2]) {
      final collection = ApkgReader.read(buildApkg(clozeData, format));

      expect({for (final t in collection.noteTypes) t.id: t.isCloze}, {1000: false, 3000: true});
      expect(collection.notes.firstWhere((n) => n.id == 100).isCloze, isFalse);
      expect(collection.notes.firstWhere((n) => n.id == 101).isCloze, isTrue);
    }
  });

  test('CONT-06 leitor marca nota com lacuna no texto', () {
    for (final format in ApkgFormat.values) {
      final notes = ApkgReader.read(buildApkg(clozeData, format)).notes;

      expect(notes.firstWhere((n) => n.id == 102).isCloze, isTrue);
      expect(notes.firstWhere((n) => n.id == 103).isCloze, isTrue);
      expect(notes.firstWhere((n) => n.id == 104).isCloze, isFalse);
    }
  });

  // O cartão de menor `ord` tem o `id` maior e está em outro deck.
  const twoCards = ApkgData(
    noteTypes: [ApkgNoteType(1000, 'Dois', ['Frente', 'Verso'])],
    decks: [ApkgDeck(1, ['Segundo']), ApkgDeck(2, ['Primeiro'])],
    notes: [ApkgNote(100, 1000, ['F', 'V']), ApkgNote(101, 1000, ['Sem cartão', 'V'])],
    cards: [ApkgCard(200, 100, 1, ord: 1), ApkgCard(201, 100, 2, ord: 0)],
    reviews: [
      ApkgReview(1000, 200, 1, type: 0),
      ApkgReview(1002, 201, 3, type: 3),
      ApkgReview(1001, 201, 0, type: 1),
      ApkgReview(1003, 200, 4, type: 1),
    ],
  );

  test('CONT-07 leitor usa o cartão de menor ord', () {
    for (final format in ApkgFormat.values) {
      final notes = ApkgReader.read(buildApkg(twoCards, format)).notes;

      // A nota sem cartão não entra; a de dois cartões entra uma vez.
      expect(notes.map((n) => n.id), [100]);
      expect(notes.single.deckId, 2);
      expect(notes.single.deckName, 'Primeiro');
    }
  });

  test('SUB-06 cartão em deck filtrado entra no deck de origem', () {
    const filtered = ApkgData(
      noteTypes: [ApkgNoteType(1000, 'Dois', ['Frente', 'Verso'])],
      decks: [ApkgDeck(1, ['Origem']), ApkgDeck(2, ['Filtrado'])],
      notes: [ApkgNote(100, 1000, ['F', 'V'])],
      cards: [ApkgCard(200, 100, 2, originalDeckId: 1)],
    );
    for (final format in ApkgFormat.values) {
      final notes = ApkgReader.read(buildApkg(filtered, format)).notes;

      expect(notes.single.deckId, 1);
      expect(notes.single.deckName, 'Origem');
    }
  });

  test('HIS-04 revisões do primeiro cartão', () {
    for (final format in ApkgFormat.values) {
      final reviews = ApkgReader.read(buildApkg(twoCards, format)).notes.single.reviews;

      expect(reviews.map((r) => (r.id, r.ease, r.type)), [(1001, 0, 1), (1002, 3, 3)]);
    }
  });

  test('ANKI-05 leitor recusa JSON inválido nos formatos antigos', () {
    final badJson = zipOf({'collection.anki2': legacyDatabase(sample, models: '{quebrado')});

    expect(() => ApkgReader.read(badJson), throwsImportReason(ImportReason.apkgCorrupted));
  });

  test('ANKI-05 leitor recusa versão antiga desconhecida', () {
    final apkg = buildApkg(sample, ApkgFormat.anki21, version: 12);

    expect(
      () => ApkgReader.read(apkg),
      throwsA(isA<RuleError>()
          .having((e) => e.importReason, 'importReason', ImportReason.apkgUnknownVersion)
          .having((e) => e.detail, 'detail', '12')),
    );
  });

  test('ANKI-05 leitor recusa bytes que não são zip', () {
    expect(
      () => ApkgReader.read(Uint8List.fromList('{"versao_formato": 2}'.codeUnits)),
      throwsImportReason(ImportReason.apkgNotZip),
    );
    expect(() => ApkgReader.read(Uint8List(0)), throwsImportReason(ImportReason.apkgNotZip));
  });

  test('ANKI-05 leitor recusa zip sem banco', () {
    final zip = zipOf({'media': '{}'.codeUnits, 'leia-me.txt': 'oi'.codeUnits});

    expect(() => ApkgReader.read(zip), throwsImportReason(ImportReason.apkgNoDatabase));
  });

  test('ANKI-05 leitor recusa banco corrompido', () {
    final garbage = zipOf({'collection.anki21b': zstdWithoutSize(List.filled(8192, 0x7A))});
    final noTables = zipOf({'collection.anki21b': zstdWithoutSize(const [])});

    expect(() => ApkgReader.read(garbage), throwsImportReason(ImportReason.apkgCorrupted));
    expect(() => ApkgReader.read(noTables), throwsImportReason(ImportReason.apkgCorrupted));
  });

  test('ANKI-05 leitor recusa zstd inválido', () {
    final notZstd = zipOf({'collection.anki21b': List.filled(64, 0x11)});
    final truncated = zipOf({
      'collection.anki21b': zstdWithoutSize(latestDatabase(sample)).sublist(0, 20),
    });

    expect(() => ApkgReader.read(notZstd), throwsImportReason(ImportReason.apkgBadCompression));
    expect(() => ApkgReader.read(truncated), throwsImportReason(ImportReason.apkgBadCompression));
  });

  test('ANKI-05 leitor recusa versão desconhecida', () {
    final apkg = buildApkg(sample, ApkgFormat.latest, version: 19);

    expect(
      () => ApkgReader.read(apkg),
      throwsA(isA<RuleError>()
          .having((e) => e.importReason, 'importReason', ImportReason.apkgUnknownVersion)
          .having((e) => e.detail, 'detail', '19')),
    );
  });

  test('ANKI-05 leitor apaga o temporário mesmo em erro', () {
    final root = Directory.systemTemp.createTempSync('apkg_reader_test_');
    addTearDown(() => root.deleteSync(recursive: true));
    final valid = buildApkg(sample, ApkgFormat.latest);
    final corrupted = zipOf({'collection.anki21b': zstdWithoutSize(List.filled(8192, 0x7A))});
    T inRoot<T>(T Function() body) => IOOverrides.runZoned(body, getSystemTempDirectory: () => root);

    expect(inRoot(() => ApkgReader.read(valid)).notes, hasLength(2));
    expect(root.listSync(), isEmpty);

    expect(() => inRoot(() => ApkgReader.read(corrupted)), throwsImportReason(ImportReason.apkgCorrupted));
    expect(root.listSync(), isEmpty);
  });
}
