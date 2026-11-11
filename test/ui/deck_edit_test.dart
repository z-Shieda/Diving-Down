import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Abre o menu do deck [name] e escolhe [action].
Future<void> deckMenu(WidgetTester tester, String name, String action) async {
  await tester.tap(find.descendant(
    of: find.widgetWithText(ListTile, name),
    matching: find.byWidgetPredicate((w) => w is PopupMenuButton),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action).last);
  await tester.pumpAndSettle();
}

Future<void> renameTo(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField), name);
  await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
  await tester.pumpAndSettle();
}

Future<List<String>> deckNames(AppDatabase db) async =>
    (await DeckService(db).list()).map((d) => d.name).toList();

void main() {
  setUp(resetPrefs);

  testWidgets('EDIT-04 tela recusa renomear com nome vazio ou repetido', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await DeckService(db).create('Inglês B1', DeckLanguage.en);
    await pumpApp(tester, db);

    await deckMenu(tester, 'Inglês B1', 'Renomear');
    await renameTo(tester, ' japonês n5 ');
    expect(find.text('Já existe um deck com esse nome.'), findsOneWidget);

    await renameTo(tester, '   ');
    expect(find.text('O deck precisa de um nome.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await deckNames(db), ['Inglês B1', 'Japonês N5']);
  });

  testWidgets('EDIT-04 tela mostra o deck com o nome novo', (tester) async {
    final db = openDb();
    await DeckService(db).create('Inglês B1', DeckLanguage.en);
    await pumpApp(tester, db);

    await deckMenu(tester, 'Inglês B1', 'Renomear');
    await renameTo(tester, 'Inglês B2');

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(ListTile, 'Inglês B2'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Inglês B1'), findsNothing);
    expect(await deckNames(db), ['Inglês B2']);
  });

  testWidgets('EDIT-05 tela pede confirmação e apaga o deck', (tester) async {
    final db = openDb();
    final japanese = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final english = await DeckService(db).create('Inglês B1', DeckLanguage.en);
    final card = await CardService(db).add(japanese.id, '水', 'água', null);
    await CardService(db).add(english.id, 'water', 'água', null);
    await ReviewService(db).record(card.id, Grade.good);
    await pumpApp(tester, db);

    // Cancelar não apaga nada.
    await deckMenu(tester, 'Japonês N5', 'Apagar');
    expect(find.text('Apagar o deck "Japonês N5" com os cartões e revisões?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Japonês N5'), findsOneWidget);
    expect(await deckNames(db), ['Inglês B1', 'Japonês N5']);

    // Confirmar apaga o deck, os cartões e as revisões dele.
    await deckMenu(tester, 'Japonês N5', 'Apagar');
    await tester.tap(find.widgetWithText(FilledButton, 'Apagar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Japonês N5'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Inglês B1'), findsOneWidget);
    expect(await deckNames(db), ['Inglês B1']);
    expect((await db.select(db.cards).get()).map((c) => c.front), ['water']);
    expect(await db.select(db.reviews).get(), isEmpty);
  });

  const limitOption = 'Cartões novos por dia';

  /// Deck "Japonês N5" com três cartões novos, app aberto na lista.
  Future<AppDatabase> openNewCardsDeck(WidgetTester tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    for (final front in ['水', '火', '木']) {
      await CardService(db).add(deck.id, front, 'verso de $front', null);
    }
    await pumpApp(tester, db);
    return db;
  }

  Future<int> savedLimit(AppDatabase db) async => (await DeckService(db).list()).single.newCardsPerDay;

  testWidgets('NEW-02 salvar limite muda a contagem', (tester) async {
    final db = await openNewCardsDeck(tester);
    expect(find.text('3 para hoje'), findsOneWidget);

    // O formulário abre com o limite atual; 0 não traz cartão novo.
    await deckMenu(tester, 'Japonês N5', limitOption);
    expect(find.widgetWithText(TextField, '20'), findsOneWidget);
    await renameTo(tester, '0');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('0 para hoje'), findsOneWidget);
    expect(await savedLimit(db), 0);

    await deckMenu(tester, 'Japonês N5', limitOption);
    expect(find.widgetWithText(TextField, '0'), findsOneWidget);
    await renameTo(tester, '1');
    expect(find.text('1 para hoje'), findsOneWidget);
    expect(find.text('0 para hoje'), findsNothing);
    expect(await savedLimit(db), 1);

    // A fila do dia usa o limite: a revisão traz só um cartão.
    await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bom'));
    await tester.pumpAndSettle();
    expect(find.text('Sessão encerrada'), findsOneWidget);
    expect(find.text('Acertos: 1, Erros: 0'), findsOneWidget);
  });

  testWidgets('NEW-03 tela mostra erro do limite', (tester) async {
    final db = await openNewCardsDeck(tester);

    for (final invalid in ['abc', '-1', '1000', '1.5', '']) {
      await deckMenu(tester, 'Japonês N5', limitOption);
      expect(find.text('O limite precisa ser um número de 0 a 999.'), findsNothing, reason: invalid);

      await renameTo(tester, invalid);

      expect(find.text('O limite precisa ser um número de 0 a 999.'), findsOneWidget, reason: invalid);
      expect(find.byType(AlertDialog), findsOneWidget, reason: invalid);
      expect(await savedLimit(db), 20, reason: invalid);

      await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 para hoje'), findsOneWidget);
  });
}
