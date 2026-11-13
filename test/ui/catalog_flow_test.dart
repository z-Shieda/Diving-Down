import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'catalog_page_test.dart' show addButton, addFromCatalog, inTile, waitFor;
import 'deck_edit_test.dart' show deckMenu, renameTo;

/// Toca no ícone "Conteúdo pronto" da lista de decks e espera o catálogo real.
Future<void> openCatalogByIcon(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Conteúdo pronto'));
  await tester.pump();
  await waitFor(tester, find.text('Kanji básicos'));
}

Future<void> backToDecks(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
  // A lista recarrega do banco ao voltar.
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
}

Future<List<String>> deckNames(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => DeckService(db).list()))!.map((d) => d.name).toList();

void main() {
  setUp(resetPrefs);

  testWidgets('CAT-01 abrir pelo ícone Conteúdo pronto e voltar com o deck novo na lista', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    expect(find.text('Nenhum deck ainda'), findsOneWidget);

    await openCatalogByIcon(tester);
    expect(find.text('Conteúdo pronto'), findsOneWidget);
    await addFromCatalog(tester, 'Hiragana', 'Deck adicionado: Hiragana');
    await backToDecks(tester);

    expect(find.text('Conteúdo pronto'), findsNothing);
    final tile = find.widgetWithText(ListTile, 'Hiragana');
    expect(tile, findsOneWidget);
    expect(find.descendant(of: tile, matching: find.text('Japonês')), findsOneWidget);
    expect(find.descendant(of: tile, matching: find.text('20 para hoje')), findsOneWidget);
    expect(await deckNames(tester, db), ['Hiragana']);
  });

  testWidgets('CAT-04 apagar o deck volta Adicionar', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    await openCatalogByIcon(tester);
    await addFromCatalog(tester, 'Hiragana', 'Deck adicionado: Hiragana');
    await backToDecks(tester);

    await deckMenu(tester, 'Hiragana', 'Apagar');
    await tester.tap(find.widgetWithText(FilledButton, 'Apagar'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Hiragana'), findsNothing);
    expect(await deckNames(tester, db), isEmpty);

    await openCatalogByIcon(tester);
    expect(addButton('Hiragana'), findsOneWidget);
    expect(tester.widget<FilledButton>(addButton('Hiragana')).onPressed, isNotNull);
    expect(inTile('Hiragana', find.text('Já adicionado')), findsNothing);
  });

  testWidgets('CAT-05 renomear o deck mantém Já adicionado', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    await openCatalogByIcon(tester);
    await addFromCatalog(tester, 'Katakana', 'Deck adicionado: Katakana');
    await backToDecks(tester);

    await deckMenu(tester, 'Katakana', 'Renomear');
    await renameTo(tester, 'Meu katakana');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Meu katakana'), findsOneWidget);
    expect(await deckNames(tester, db), ['Meu katakana']);

    await openCatalogByIcon(tester);
    expect(inTile('Katakana', find.text('Já adicionado')), findsOneWidget);
    expect(inTile('Katakana', find.byType(FilledButton)), findsNothing);
    expect(addButton('Hiragana'), findsOneWidget);
  });
}
