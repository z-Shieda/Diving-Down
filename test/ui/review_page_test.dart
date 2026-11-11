import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/daily_queue_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

const fronts = ['水', '火', '木'];

/// Deck "Japonês N5" com [cardCount] cartões, app aberto nos cartões dele.
Future<AppDatabase> openDeck(
  WidgetTester tester, {
  int cardCount = 3,
  DateTime Function() now = DateTime.now,
}) async {
  final db = openDb();
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  for (final front in fronts.take(cardCount)) {
    await CardService(db).add(deck.id, front, 'verso de $front', null);
  }
  await pumpApp(tester, db, now: now);
  await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
  await tester.pumpAndSettle();
  return db;
}

final today = DateTime(2026, 11, 10, 12);

DateTime daysFromToday(int days) => DateTime(today.year, today.month, today.day + days, 12);

/// Deck com um cartão por entrada: `null` é cartão novo; n é "Bom" dado há n
/// dias. "Bom" em cartão novo dá 2 dias: 3 está vencido e 1 está no futuro.
Future<AppDatabase> openScheduledDeck(WidgetTester tester, Map<String, int?> daysSinceGood) async {
  final db = openDb();
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  for (final MapEntry(key: front, value: days) in daysSinceGood.entries) {
    final card = await CardService(db).add(deck.id, front, 'verso de $front', null);
    if (days != null) {
      await ReviewService(db, now: () => daysFromToday(-days)).record(card.id, Grade.good);
    }
  }
  await pumpApp(tester, db, now: () => today);
  await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
  await tester.pumpAndSettle();
  return db;
}

const allFuture = {'水': 1, '火': 1, '木': 1};

Future<void> startReview(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
  await tester.pumpAndSettle();
}

/// Frente do cartão que a tela mostra agora.
String shownFront() => fronts.singleWhere((f) => find.text(f).evaluate().isNotEmpty);

/// Revela o verso e responde.
Future<void> answer(WidgetTester tester, {required bool correct}) =>
    respond(tester, correct ? 'Bom' : 'Errei');

/// Revela o verso e toca no botão de resposta [label].
Future<void> respond(WidgetTester tester, String label) async {
  await tester.tap(find.text('Mostrar verso'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

const gradeLabels = ['Errei', 'Difícil', 'Bom', 'Fácil'];

/// O botão que tem o texto [label], de qualquer estilo.
Finder gradeButton(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );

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

  testWidgets('ANS-01 mostrar verso traz os quatro botões', (tester) async {
    await openDeck(tester);
    await startReview(tester);
    for (final label in gradeLabels) {
      expect(find.text(label), findsNothing, reason: label);
    }

    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();

    for (final label in gradeLabels) {
      expect(gradeButton(label), findsOneWidget, reason: label);
      expect(tester.widget<ButtonStyleButton>(gradeButton(label)).enabled, isTrue, reason: label);
    }
    expect(find.text('Acertei'), findsNothing);
    expect(find.text('Mostrar verso'), findsNothing);
  });

  testWidgets('ANS-01 os quatro botões cabem em 360 px de largura', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await openDeck(tester);
    await startReview(tester);

    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in gradeLabels) {
      final rect = tester.getRect(gradeButton(label));
      expect(rect.left, greaterThanOrEqualTo(0), reason: label);
      expect(rect.right, lessThanOrEqualTo(360), reason: label);
      expect(rect.bottom, lessThanOrEqualTo(640), reason: label);
    }

    // O último botão continua alcançável pelo toque.
    await tester.tap(find.text('Fácil'));
    await tester.pumpAndSettle();
    expect((await reviews(db)).map((r) => r.grade), [Grade.easy]);
  });

  testWidgets('ANS-02 tocar Errei manda o cartão para o fim', (tester) async {
    await openDeck(tester);
    await startReview(tester);

    final missed = shownFront();
    await respond(tester, 'Errei');

    expect(shownFront(), isNot(missed));
    await respond(tester, 'Bom');
    expect(shownFront(), isNot(missed));
    await respond(tester, 'Bom');
    expect(shownFront(), missed);
    expect(find.text('Sessão encerrada'), findsNothing);
  });

  testWidgets('ANS-03 tocar Difícil, Bom ou Fácil tira da fila', (tester) async {
    await openDeck(tester);
    await startReview(tester);

    final seen = <String>[];
    for (final label in ['Difícil', 'Bom', 'Fácil']) {
      expect(find.text('Sessão encerrada'), findsNothing, reason: label);
      seen.add(shownFront());
      await respond(tester, label);
    }

    expect(seen.toSet(), fronts.toSet());
    expect(find.text('Mostrar verso'), findsNothing);
    expect(find.text('Sessão encerrada'), findsOneWidget);
  });

  testWidgets('ANS-04 cada toque grava a resposta', (tester) async {
    var now = DateTime(2026, 11, 10, 9, 30, 5);
    final db = await openDeck(tester, now: () => now);
    await startReview(tester);

    const answers = {
      'Errei': Grade.again,
      'Difícil': Grade.hard,
      'Bom': Grade.good,
      'Fácil': Grade.easy,
    };
    var count = 0;
    for (final MapEntry(key: label, value: grade) in answers.entries) {
      final front = shownFront();
      await respond(tester, label);

      final saved = await reviews(db);
      expect(saved, hasLength(++count), reason: label);
      expect(await frontOf(db, saved.last.cardId), front, reason: label);
      expect(saved.last.grade, grade, reason: label);
      expect(saved.last.reviewedAt, now, reason: label);
      expect(saved.last.isPractice, isFalse, reason: label);
      now = now.add(const Duration(minutes: 1));
    }
  });

  testWidgets('ANS-05 placar conta as quatro respostas', (tester) async {
    final db = await openDeck(tester);
    await startReview(tester);

    final missed = shownFront();
    await respond(tester, 'Errei');
    await respond(tester, 'Bom');
    await respond(tester, 'Fácil');
    expect(shownFront(), missed);
    await respond(tester, 'Difícil');

    expect(find.text('Sessão encerrada'), findsOneWidget);
    expect(find.text('Acertos: 3, Erros: 1'), findsOneWidget);
    expect(
      (await reviews(db)).map((r) => r.grade),
      [Grade.again, Grade.good, Grade.easy, Grade.hard],
    );
  });

  testWidgets('DAY-01 tela revisa só os cartões do dia', (tester) async {
    final db = await openScheduledDeck(tester, {'水': 3, '火': 1, '木': null});
    await startReview(tester);

    final seen = <String>[];
    while (find.text('Mostrar verso').evaluate().isNotEmpty) {
      seen.add(shownFront());
      await respond(tester, 'Bom');
    }

    expect(seen, unorderedEquals(['水', '木']));
    expect(find.text('Acertos: 2, Erros: 0'), findsOneWidget);
    expect((await reviews(db)).skip(2).map((r) => r.isPractice), [false, false]);

    // Depois de responder, não sobra nada para hoje.
    await tester.tap(find.widgetWithText(FilledButton, 'Concluir'));
    await tester.pumpAndSettle();
    await startReview(tester);
    expect(find.text('Nada para revisar hoje'), findsOneWidget);
  });

  testWidgets('DAY-04 tela mostra nada para revisar e o botão', (tester) async {
    final db = await openScheduledDeck(tester, allFuture);

    await startReview(tester);

    expect(find.text('Nada para revisar hoje'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Revisar tudo mesmo assim'), findsOneWidget);
    expect(find.text('Mostrar verso'), findsNothing);
    expect(find.text('Este deck não tem cartões.'), findsNothing);

    // Cancelar volta aos cartões sem abrir sessão.
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Nada para revisar hoje'), findsNothing);
    expect(find.text('Mostrar verso'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Japonês N5'), findsOneWidget);
    expect(await reviews(db), hasLength(3));
  });

  testWidgets('DAY-05 revisar tudo abre todos os cartões', (tester) async {
    await openScheduledDeck(tester, allFuture);
    await startReview(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Revisar tudo mesmo assim'));
    await tester.pumpAndSettle();

    expect(find.text('Nada para revisar hoje'), findsNothing);
    final seen = <String>[];
    while (find.text('Mostrar verso').evaluate().isNotEmpty) {
      seen.add(shownFront());
      await respond(tester, 'Bom');
    }
    expect(seen, unorderedEquals(fronts));
    expect(find.text('Acertos: 3, Erros: 0'), findsOneWidget);
  });

  testWidgets('DAY-05 treino livre tem todos os cartões em ordem aleatória', (tester) async {
    // Uma semente que embaralha os três cartões numa ordem diferente da criação.
    final seed = List.generate(50, (i) => i).firstWhere(
          (s) => !listEquals([...fronts]..shuffle(Random(s)), fronts),
        );
    final expected = [...fronts]..shuffle(Random(seed));
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    for (final front in fronts) {
      final card = await CardService(db).add(deck.id, front, 'verso de $front', null);
      await ReviewService(db, now: () => daysFromToday(-1)).record(card.id, Grade.good);
    }
    await pumpApp(tester, db, now: () => today, random: Random(seed));
    await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
    await tester.pumpAndSettle();
    await startReview(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Revisar tudo mesmo assim'));
    await tester.pumpAndSettle();

    final seen = <String>[];
    while (find.text('Mostrar verso').evaluate().isNotEmpty) {
      seen.add(shownFront());
      await respond(tester, 'Bom');
    }
    expect(seen, expected);
  });

  testWidgets('DAY-06 resposta no treino grava a marca', (tester) async {
    final db = await openScheduledDeck(tester, allFuture);
    await startReview(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Revisar tudo mesmo assim'));
    await tester.pumpAndSettle();

    await respond(tester, 'Fácil');
    await respond(tester, 'Errei');

    final practice = (await reviews(db)).skip(3).toList();
    expect(practice.map((r) => (r.grade, r.isPractice)), [
      (Grade.easy, true),
      (Grade.again, true),
    ]);
    expect(practice.first.reviewedAt, today);

    // A agenda não muda: os três continuam vencendo amanhã.
    final deck = (await DeckService(db).list()).single;
    final tomorrow = DailyQueueService(db, now: () => daysFromToday(1));
    expect(await tomorrow.countFor(deck.id), 3);
  });
}
