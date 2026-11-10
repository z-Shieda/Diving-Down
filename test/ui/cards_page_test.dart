import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Banco com o deck "Japonês N5" e o app aberto nos cartões dele.
Future<(AppDatabase, Deck)> openDeck(WidgetTester tester, {List<(String, String)> cards = const []}) async {
  final db = openDb();
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  for (final (front, back) in cards) {
    await CardService(db).add(deck.id, front, back, null);
  }
  await pumpApp(tester, db);
  await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
  await tester.pumpAndSettle();
  return (db, deck);
}

Finder field(String label) => find.widgetWithText(TextField, label);

Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('CARD-01 tela mostra o cartão adicionado na lista', (tester) async {
    final (db, deck) = await openDeck(tester);
    expect(find.text('Nenhum cartão ainda'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Adicionar cartão'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Frente'), 'ありがとう');
    await tester.enterText(field('Leitura'), 'arigatou');
    await tester.enterText(field('Verso'), 'obrigado');
    await tapSave(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(ListTile, 'ありがとう'), findsOneWidget);
    expect(find.text('Nenhum cartão ainda'), findsNothing);
    final saved = await CardService(db).listByDeck(deck.id);
    expect(saved.map((c) => (c.front, c.back, c.reading)), [('ありがとう', 'obrigado', 'arigatou')]);
  });

  testWidgets('CARD-02 tela mostra "Frente e verso são obrigatórios."', (tester) async {
    final (db, deck) = await openDeck(tester);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Adicionar cartão'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Frente'), '   ');
    await tester.enterText(field('Verso'), 'obrigado');
    await tapSave(tester);

    expect(find.text('Frente e verso são obrigatórios.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await CardService(db).listByDeck(deck.id), isEmpty);
  });

  testWidgets('EDIT-01 tela recusa edição com verso vazio', (tester) async {
    final (db, deck) = await openDeck(tester, cards: [('水', 'água')]);

    await tester.tap(find.widgetWithText(ListTile, '水'));
    await tester.pumpAndSettle();
    expect(find.text('Editar cartão'), findsOneWidget);
    await tester.enterText(field('Verso'), '');
    await tapSave(tester);

    expect(find.text('Frente e verso são obrigatórios.'), findsOneWidget);
    final saved = await CardService(db).listByDeck(deck.id);
    expect(saved.map((c) => (c.front, c.back)), [('水', 'água')]);
  });

  testWidgets('EDIT-02 apagar pede confirmação', (tester) async {
    final (db, deck) = await openDeck(tester, cards: [('水', 'água'), ('火', 'fogo')]);
    final deleteWater = find.descendant(
      of: find.widgetWithText(ListTile, '水'),
      matching: find.byTooltip('Apagar'),
    );

    // Pedir para apagar abre a confirmação; cancelar não apaga nada.
    await tester.tap(deleteWater);
    await tester.pumpAndSettle();
    expect(find.text('Apagar este cartão e as revisões dele?'), findsOneWidget);
    expect((await CardService(db).listByDeck(deck.id)).length, 2);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, '水'), findsOneWidget);
    expect((await CardService(db).listByDeck(deck.id)).length, 2);

    // Confirmar apaga só esse cartão.
    await tester.tap(deleteWater);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Apagar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, '水'), findsNothing);
    expect(find.widgetWithText(ListTile, '火'), findsOneWidget);
    expect((await CardService(db).listByDeck(deck.id)).map((c) => c.front), ['火']);
  });
}
