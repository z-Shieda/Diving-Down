import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

const fronts = ['水', '火', '木'];

/// Deck "Japonês N5" com [cardCount] cartões, app aberto nos cartões dele.
Future<AppDatabase> openDeck(WidgetTester tester, {int cardCount = 3}) async {
  final db = openDb();
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  for (final front in fronts.take(cardCount)) {
    await CardService(db).add(deck.id, front, 'verso de $front', null);
  }
  await pumpApp(tester, db);
  await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
  await tester.pumpAndSettle();
  return db;
}

Future<void> startReview(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
  await tester.pumpAndSettle();
}

/// Frente do cartão que a tela mostra agora.
String shownFront() => fronts.singleWhere((f) => find.text(f).evaluate().isNotEmpty);

/// Revela o verso e responde.
Future<void> answer(WidgetTester tester, {required bool correct}) async {
  await tester.tap(find.text('Mostrar verso'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(correct ? 'Acertei' : 'Errei'));
  await tester.pumpAndSettle();
}

Future<List<Review>> reviews(AppDatabase db) =>
    (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();

Future<String> frontOf(AppDatabase db, int cardId) async =>
    (await (db.select(db.cards)..where((c) => c.id.equals(cardId))).getSingle()).front;

void main() {
  setUp(resetPrefs);

  testWidgets('REV-01 tela mostra "Este deck não tem cartões."', (tester) async {
    final db = await openDeck(tester, cardCount: 0);

    await startReview(tester);

    expect(find.text('Este deck não tem cartões.'), findsOneWidget);
    expect(find.text('Mostrar verso'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Japonês N5'), findsOneWidget);
    expect(await reviews(db), isEmpty);
  });

  testWidgets('REV-06 tela termina com "Acertos: 3, Erros: 1"', (tester) async {
    final db = await openDeck(tester);
    await startReview(tester);

    // Errar o primeiro cartão; ele volta antes do fim.
    final missed = shownFront();
    await answer(tester, correct: false);
    final seen = <String>[];
    while (find.text('Mostrar verso').evaluate().isNotEmpty) {
      seen.add(shownFront());
      await answer(tester, correct: true);
    }

    expect(seen, hasLength(3));
    expect(seen.toSet(), fronts.toSet());
    expect(seen.last, missed);
    expect(find.text('Sessão encerrada'), findsOneWidget);
    expect(find.text('Acertos: 3, Erros: 1'), findsOneWidget);
    expect(await reviews(db), hasLength(4));

    await tester.tap(find.widgetWithText(FilledButton, 'Concluir'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Japonês N5'), findsOneWidget);
  });

  testWidgets('REV-05 cada toque na tela grava uma revisão', (tester) async {
    final db = await openDeck(tester);
    await startReview(tester);
    final before = DateTime.now();

    final first = shownFront();
    await answer(tester, correct: false);
    var saved = await reviews(db);
    expect(saved, hasLength(1));
    expect(await frontOf(db, saved[0].cardId), first);
    expect(saved[0].grade, Grade.again);
    expect(saved[0].reviewedAt.isBefore(before.subtract(const Duration(seconds: 1))), isFalse);

    final second = shownFront();
    await answer(tester, correct: true);
    saved = await reviews(db);
    expect(saved, hasLength(2));
    expect(await frontOf(db, saved[1].cardId), second);
    expect(saved[1].grade, Grade.good);
  });

  testWidgets('REV-07 sair da tela no meio mantém as revisões', (tester) async {
    final db = await openDeck(tester);
    await startReview(tester);

    await answer(tester, correct: true);
    await answer(tester, correct: false);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Japonês N5'), findsOneWidget);
    expect((await reviews(db)).map((r) => r.grade), [Grade.good, Grade.again]);
  });
}
