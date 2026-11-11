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
