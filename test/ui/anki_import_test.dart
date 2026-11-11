import 'dart:convert';
import 'dart:typed_data';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/ui/anki_import_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/apkg_fixture.dart';
import 'app_harness.dart';
import 'import_export_test.dart' show rowCounts, tapImport;

/// Seletor simulado: [toOpen] é o arquivo escolhido.
class FakeApkgFiles implements DeckFiles {
  FakeApkgFiles(this.toOpen);

  DeckFile? toOpen;
  int opened = 0;

  @override
  Future<DeckFile?> open() async {
    opened++;
    return toOpen;
  }

  @override
  Future<bool> save(String fileName, String contents) async => false;
}

/// Um deck, um tipo de nota com três campos e duas notas.
const kana = ApkgData(
  noteTypes: [
    ApkgNoteType(10, 'Básico+', ['Kana', 'Romaji', 'Dica']),
  ],
  decks: [
    ApkgDeck(1, ['Tofugu', 'Hiragana']),
  ],
  notes: [
    ApkgNote(1000, 10, ['あ', 'a', 'ah']),
    ApkgNote(2000, 10, ['い', 'i', 'ee']),
  ],
  cards: [ApkgCard(1, 1000, 1), ApkgCard(2, 2000, 1)],
);

FakeApkgFiles pick(ApkgData data, {String name = 'All Decks.apkg'}) =>
    FakeApkgFiles(DeckFile(name, buildApkg(data, ApkgFormat.latest)));

void main() {
  setUp(resetPrefs);

  testWidgets('ANKI-01 escolher apkg abre a tela', (tester) async {
    final db = openDb();
    await pumpApp(tester, db, files: pick(kana));

    await tapImport(tester);

    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(find.text('Importar do Anki'), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('ANKI-01 extensão em maiúsculas também abre a tela', (tester) async {
    await pumpApp(tester, openDb(), files: pick(kana, name: 'DECK.APKG'));

    await tapImport(tester);

    expect(find.text('Importar do Anki'), findsOneWidget);
  });

  testWidgets('ANKI-05 tela recusa arquivo inválido', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final files = FakeApkgFiles(DeckFile('x.apkg', Uint8List.fromList(utf8.encode('não é zip'))));
    await pumpApp(tester, db, files: files);
    final before = await rowCounts(db);

    await tapImport(tester);

    expect(find.text('Arquivo inválido: o arquivo não é um pacote do Anki'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), before);

    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    files.toOpen = DeckFile('y.apkg', zipOf({'media': utf8.encode('{}')}));
    await tapImport(tester);

    expect(find.text('Arquivo inválido: o pacote não tem um banco do Anki'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), before);
  });

  testWidgets('ANKI-06 tela recusa arquivo sem cartões', (tester) async {
    final db = openDb();
    const onlyCloze = ApkgData(
      noteTypes: [
        ApkgNoteType(10, 'Cloze', ['Text', 'Extra'], cloze: true),
      ],
      decks: [
        ApkgDeck(1, ['Lacunas']),
      ],
      notes: [
        ApkgNote(1000, 10, ['{{c1::あ}}', '']),
      ],
      cards: [ApkgCard(1, 1000, 1)],
    );
    await pumpApp(tester, db, files: pick(onlyCloze));

    await tapImport(tester);

    expect(find.text('Arquivo inválido: nenhum cartão para importar'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('ANKI-07 json importa como antes', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final contents = await ExportService(db).exportDeck(deck.id);
    final files = FakeApkgFiles(DeckFile('deck.json', Uint8List.fromList(utf8.encode(contents))));
    await pumpApp(tester, db, files: files);

    await tapImport(tester);

    expect(find.byType(AnkiImportPage), findsNothing);
    expect(find.text('Deck importado: Japonês N5 (cópia)'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Japonês N5 (cópia)'), findsOneWidget);
    expect(await rowCounts(db), (2, 0, 0));
  });

  testWidgets('ANKI-07 outra extensão segue a regra do json', (tester) async {
    final db = openDb();
    final files = FakeApkgFiles(DeckFile('notas.txt', Uint8List.fromList(utf8.encode('texto'))));
    await pumpApp(tester, db, files: files);

    await tapImport(tester);

    expect(find.text('Arquivo inválido: o arquivo não é JSON'), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });
}
