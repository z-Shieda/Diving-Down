import 'dart:convert';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

/// Seletor de arquivos simulado: [toOpen] é o arquivo escolhido (`null` = cancelou);
/// [saveAs] `false` simula cancelar o salvar.
class FakeDeckFiles implements DeckFiles {
  String? toOpen;
  bool saveAs = true;
  int opened = 0;
  final saved = <String, String>{};

  @override
  Future<DeckFile?> open() async {
    opened++;
    final contents = toOpen;
    return contents == null ? null : DeckFile('deck.json', utf8.encode(contents));
  }

  @override
  Future<bool> save(String fileName, String contents) async {
    if (saveAs) saved[fileName] = contents;
    return saveAs;
  }
}

/// Deck "Japonês N5" com 1 cartão e 1 revisão.
Future<Deck> seed(AppDatabase db) async {
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  final card = await CardService(db).add(deck.id, 'ありがとう', 'obrigado', 'arigatou');
  await ReviewService(db).record(card.id, Grade.good);
  return deck;
}

Future<(int, int, int)> rowCounts(AppDatabase db) async => (
      (await db.select(db.decks).get()).length,
      (await db.select(db.cards).get()).length,
      (await db.select(db.reviews).get()).length,
    );

Future<void> tapImport(WidgetTester tester, {String tooltip = 'Importar'}) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> tapExport(WidgetTester tester, String deckName) async {
  await tester.tap(find.descendant(
    of: find.widgetWithText(ListTile, deckName),
    matching: find.byWidgetPredicate((w) => w is PopupMenuButton),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Exportar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('EXP-03 tela mostra "Arquivo inválido: <motivo>"', (tester) async {
    final db = openDb();
    await seed(db);
    final files = FakeDeckFiles();
    await pumpApp(tester, db, files: files);
    final before = await rowCounts(db);

    files.toOpen = 'isto não é json {';
    await tapImport(tester);
    expect(find.text('Arquivo inválido: o arquivo não é JSON'), findsOneWidget);
    expect(await rowCounts(db), before);

    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    files.toOpen = jsonEncode({
      'versao_formato': 3,
      'deck': {'nome': 'Francês', 'idioma': 'ja'},
      'cartoes': <Object>[],
      'revisoes': <Object>[],
    });
    await tapImport(tester);
    expect(find.text('Arquivo inválido: versão de formato desconhecida: 3'), findsOneWidget);
    expect(await rowCounts(db), before);
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Japonês N5'), findsOneWidget);
  });

  testWidgets('EXP-03 cancelar o seletor de arquivo não muda nada', (tester) async {
    final db = openDb();
    await seed(db);
    final files = FakeDeckFiles()..toOpen = null;
    await pumpApp(tester, db, files: files);
    final before = await rowCounts(db);

    await tapImport(tester);

    expect(files.opened, 1);
    expect(find.byType(SnackBar), findsNothing);
    expect(await rowCounts(db), before);
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('EXP-02 tela importa o arquivo e mostra o deck', (tester) async {
    final db = openDb();
    final deck = await seed(db);
    final files = FakeDeckFiles()..toOpen = await ExportService(db).exportDeck(deck.id);
    await pumpApp(tester, db, files: files);

    await tapImport(tester);

    expect(find.text('Deck importado: Japonês N5 (cópia)'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Japonês N5 (cópia)'), findsOneWidget);
    expect(await rowCounts(db), (2, 2, 2));
  });

  testWidgets('EXP-01 tela salva o arquivo exportado do deck', (tester) async {
    final db = openDb();
    final deck = await seed(db);
    final files = FakeDeckFiles();
    await pumpApp(tester, db, files: files);

    await tapExport(tester, 'Japonês N5');

    expect(files.saved.keys, ['Japonês N5.json']);
    expect(jsonDecode(files.saved['Japonês N5.json']!),
        jsonDecode(await ExportService(db).exportDeck(deck.id)));
    expect(find.text('Deck exportado.'), findsOneWidget);
  });

  testWidgets('EXP-01 cancelar o salvar não mostra exportado', (tester) async {
    final db = openDb();
    await seed(db);
    final files = FakeDeckFiles()..saveAs = false;
    await pumpApp(tester, db, files: files);

    await tapExport(tester, 'Japonês N5');

    expect(files.saved, isEmpty);
    expect(find.text('Deck exportado.'), findsNothing);
  });

  testWidgets('UI-01 motivo de arquivo inválido aparece em inglês', (tester) async {
    SharedPreferences.setMockInitialValues({'interface_language': 'en'});
    final db = openDb();
    final files = FakeDeckFiles()
      ..toOpen = jsonEncode({
        'versao_formato': 1,
        'deck': {'nome': 'Francês', 'idioma': 'fr'},
        'cartoes': <Object>[],
        'revisoes': <Object>[],
      });
    await pumpApp(tester, db, files: files);

    await tapImport(tester, tooltip: 'Import');

    expect(find.text('Invalid file: unknown language: fr'), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });
}
