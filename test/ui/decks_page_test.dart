import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Abre o formulário de criar deck, preenche e toca em Salvar.
Future<void> submitDeck(WidgetTester tester, String name, {String? language}) async {
  await tester.tap(find.widgetWithText(FloatingActionButton, 'Criar deck'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), name);
  if (language != null) {
    await tester.tap(find.widgetWithText(ChoiceChip, language));
    await tester.pump();
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('DECK-05 lista vazia mostra aviso e botão', (tester) async {
    await pumpApp(tester, openDb());

    expect(find.text('Nenhum deck ainda'), findsOneWidget);
    final button = find.widgetWithText(FloatingActionButton, 'Criar deck');
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Salvar'), findsOneWidget);
  });

  testWidgets('DECK-01 tela mostra o deck criado na lista', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);

    await submitDeck(tester, 'Japonês N5', language: 'Japonês');

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(ListTile, 'Japonês N5'), findsOneWidget);
    expect(find.text('Nenhum deck ainda'), findsNothing);
    final saved = await DeckService(db).list();
    expect(saved.map((d) => (d.name, d.language)), [('Japonês N5', DeckLanguage.ja)]);
  });

  testWidgets('DECK-02 tela mostra "O deck precisa de um nome."', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);

    await submitDeck(tester, '   ', language: 'Japonês');

    expect(find.text('O deck precisa de um nome.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await DeckService(db).list(), isEmpty);
  });

  testWidgets('DECK-03 tela mostra "Escolha o idioma do deck."', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);

    await submitDeck(tester, 'Japonês N5');

    expect(find.text('Escolha o idioma do deck.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await DeckService(db).list(), isEmpty);
  });

  testWidgets('DECK-04 tela mostra "Já existe um deck com esse nome."', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await pumpApp(tester, db);

    await submitDeck(tester, ' japonês n5 ', language: 'Inglês');

    expect(find.text('Já existe um deck com esse nome.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect((await DeckService(db).list()).map((d) => d.name), ['Japonês N5']);
  });

  testWidgets('DAY-08 lista mostra N para hoje', (tester) async {
    final today = DateTime(2026, 11, 10, 12);
    DateTime daysAgo(int days) => DateTime(today.year, today.month, today.day - days, 12);
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await DeckService(db).create('Vazio', DeckLanguage.en);
    final cards = CardService(db);
    final due = await cards.add(deck.id, '水', 'água', null);
    final future = await cards.add(deck.id, '火', 'fogo', null);
    await cards.add(deck.id, '木', 'árvore', null);
    // "Bom" em cartão novo dá 2 dias: há 3 dias já venceu, ontem ainda não.
    await ReviewService(db, now: () => daysAgo(3)).record(due.id, Grade.good);
    await ReviewService(db, now: () => daysAgo(1)).record(future.id, Grade.good);

    await pumpApp(tester, db, now: () => today);

    Finder inDeck(String name, String text) => find.descendant(
          of: find.widgetWithText(ListTile, name),
          matching: find.text(text),
        );
    expect(inDeck('Japonês N5', '2 para hoje'), findsOneWidget);
    expect(inDeck('Vazio', '0 para hoje'), findsOneWidget);

    // Responder um cartão e voltar da revisão e dos cartões.
    await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bom'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(inDeck('Japonês N5', '1 para hoje'), findsOneWidget);
    expect(inDeck('Japonês N5', '2 para hoje'), findsNothing);
  });

  /// Deck com um cartão marcado "Errei" às 23:50: vence no dia seguinte.
  Future<AppDatabase> deckDueTomorrow(DateTime lateAtNight) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '水', 'água', null);
    await ReviewService(db, now: () => lateAtNight).record(card.id, Grade.again);
    return db;
  }

  testWidgets('DAY-09 lista recalcula ao voltar em outro dia', (tester) async {
    var clock = DateTime(2026, 11, 10, 23, 50);
    final db = await deckDueTomorrow(clock);
    await pumpApp(tester, db, now: () => clock);
    expect(find.text('0 para hoje'), findsOneWidget);

    clock = DateTime(2026, 11, 11, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('1 para hoje'), findsOneWidget);
  });

  testWidgets('DAY-09 lista recalcula à meia-noite com o app aberto', (tester) async {
    var clock = DateTime(2026, 11, 10, 23, 50);
    final db = await deckDueTomorrow(clock);
    await pumpApp(tester, db, now: () => clock);
    expect(find.text('0 para hoje'), findsOneWidget);

    clock = DateTime(2026, 11, 11, 0, 0, 2);
    await tester.pump(const Duration(minutes: 10, seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('1 para hoje'), findsOneWidget);
  });

  testWidgets('DAY-08 lista atualiza ao voltar da tela de cartões', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await pumpApp(tester, db);
    expect(find.text('0 para hoje'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Frente'), '水');
    await tester.enterText(find.widgetWithText(TextField, 'Verso'), 'água');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('1 para hoje'), findsOneWidget);
  });
}
