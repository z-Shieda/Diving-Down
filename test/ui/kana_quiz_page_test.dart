import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/kana_quiz_page.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'kana_quiz_setup_test.dart' show chartOf;
import 'theme_test.dart' show expectDarkBackground;

final now = DateTime(2026, 11, 13, 10);

/// あ行: kana e romaji nos dois sentidos.
const aRow = {'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o'};
final aRowBoth = {...aRow, for (final e in aRow.entries) e.value: e.key};

/// Abre a rodada das linhas [rowIds] de [script] por cima da lista de decks.
Future<AppDatabase> openQuiz(
  WidgetTester tester, {
  KanaScript script = KanaScript.hiragana,
  Set<String> rowIds = const {'あ'},
  int seed = 1,
}) async {
  final db = openDb();
  await pumpApp(tester, db);
  final chart = await chartOf(tester, script);
  Navigator.of(tester.element(find.byType(DecksPage))).push(MaterialPageRoute<void>(
    builder: (_) => KanaQuizPage(db: db, chart: chart, rowIds: rowIds, now: () => now, random: Random(seed)),
  ));
  await tester.pumpAndSettle();
  return db;
}

String prompt(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('kana-quiz-prompt'))).data!;

Finder option(String text) => find.byKey(ValueKey('kana-quiz-option:$text'));

List<String> optionsOnScreen(WidgetTester tester) => [
      for (final e in find
          .byWidgetPredicate((w) =>
              w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('kana-quiz-option:'))
          .evaluate())
        (e.widget.key! as ValueKey<String>).value.substring('kana-quiz-option:'.length),
    ];

Future<void> choose(WidgetTester tester, String text) async {
  await tester.ensureVisible(option(text));
  await tester.tap(option(text));
  await tester.pumpAndSettle();
}

Future<void> tapContinue(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Continuar'));
  await tester.tap(find.text('Continuar'));
  await tester.pumpAndSettle();
}

/// Responde à pergunta da tela de あ行, certo ou errado. Devolve o (kana, romaji) dela.
Future<(String, String)> answer(WidgetTester tester, {required bool right}) async {
  final p = prompt(tester);
  final correct = aRowBoth[p]!;
  await choose(tester, right ? correct : optionsOnScreen(tester).firstWhere((o) => o != correct));
  return aRow.containsKey(p) ? (p, correct) : (correct, p);
}

Future<List<KanaQuizAttempt>> attempts(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => (db.select(db.kanaQuizAttempts)..orderBy([(a) => OrderingTerm(expression: a.id)])).get()))!;

void main() {
  setUp(resetPrefs);

  testWidgets('QUIZ-03 tela faz 10 perguntas só da linha marcada, nos dois sentidos', (tester) async {
    await openQuiz(tester);

    final prompts = <String>[];
    for (var i = 1; i <= 10; i++) {
      expect(find.text('Pergunta $i de 10'), findsOneWidget);
      prompts.add(prompt(tester));
      expect(aRowBoth.keys, contains(prompts.last));
      expect(optionsOnScreen(tester), hasLength(4));
      await answer(tester, right: true);
      await tapContinue(tester);
    }

    expect(find.text('Acertou 10 de 10'), findsOneWidget);
    // QUIZ-04: kana→romaji e romaji→kana.
    expect(prompts.where(aRow.containsKey), isNotEmpty);
    expect(prompts.where(aRow.containsValue), isNotEmpty);
    // QUIZ-03: com 5 kana marcados, eles se repetem até 10.
    expect({for (final p in prompts) aRow.containsKey(p) ? p : aRowBoth[p]}, aRow.keys.toSet());
  });

  testWidgets('QUIZ-07 resposta gravada e marcada com Continuar', (tester) async {
    final db = await openQuiz(tester);
    final p = prompt(tester);
    final correct = aRowBoth[p]!;
    final wrong = optionsOnScreen(tester).firstWhere((o) => o != correct);
    expect(find.text('Continuar'), findsNothing);

    await choose(tester, wrong);

    expect(find.descendant(of: option(wrong), matching: find.byKey(const ValueKey('kana-quiz-mark-wrong'))),
        findsOneWidget);
    expect(find.descendant(of: option(correct), matching: find.byKey(const ValueKey('kana-quiz-mark-correct'))),
        findsOneWidget);
    expect(find.byKey(const ValueKey('kana-quiz-mark-correct')), findsOneWidget);
    expect(find.byKey(const ValueKey('kana-quiz-mark-wrong')), findsOneWidget);
    expect(find.text('Errado'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    for (final o in optionsOnScreen(tester)) {
      expect(tester.widget<OutlinedButton>(option(o)).onPressed, isNull, reason: o);
    }
    final kana = aRow.containsKey(p) ? p : correct;
    var saved = await attempts(tester, db);
    expect(saved, hasLength(1));
    expect(saved.single.kana, kana);
    expect(saved.single.correct, isFalse);
    expect(saved.single.answeredAt, now);
    // A pergunta só muda com "Continuar".
    expect(find.text('Pergunta 1 de 10'), findsOneWidget);

    await tapContinue(tester);
    expect(find.text('Pergunta 2 de 10'), findsOneWidget);
    final (secondKana, _) = await answer(tester, right: true);

    expect(find.text('Certo!'), findsOneWidget);
    expect(find.byKey(const ValueKey('kana-quiz-mark-correct')), findsOneWidget);
    expect(find.byKey(const ValueKey('kana-quiz-mark-wrong')), findsNothing);
    saved = await attempts(tester, db);
    expect(saved, hasLength(2));
    expect(saved.last.kana, secondKana);
    expect(saved.last.correct, isTrue);
    // QUIZ-10: o quiz não cria revisões.
    expect((await tester.runAsync(() => db.select(db.reviews).get()))!, isEmpty);
  });

  testWidgets('QUIZ-08 resultado com acertos e errados', (tester) async {
    await openQuiz(tester);

    final missed = <(String, String)>{};
    for (var i = 1; i <= 10; i++) {
      final pair = await answer(tester, right: i > 2);
      if (i <= 2) missed.add(pair);
      await tapContinue(tester);
    }

    expect(find.text('Acertou 8 de 10'), findsOneWidget);
    expect(find.text('Errados'), findsOneWidget);
    for (final (kana, romaji) in missed) {
      final row = find.ancestor(of: find.text(kana), matching: find.byType(Row));
      expect(find.descendant(of: row, matching: find.text(romaji)), findsOneWidget, reason: kana);
    }
    // Os kana certos não aparecem como errados.
    for (final k in aRow.keys.where((k) => !missed.any((m) => m.$1 == k))) {
      expect(find.text(k), findsNothing, reason: k);
    }
    expect(find.widgetWithText(FilledButton, 'Jogar de novo'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Voltar'), findsOneWidget);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(KanaQuizPage), findsNothing);
    expect(find.byType(DecksPage), findsOneWidget);
  });

  testWidgets('QUIZ-08 Jogar de novo recomeça com as mesmas linhas', (tester) async {
    await openQuiz(tester);
    for (var i = 1; i <= 10; i++) {
      await answer(tester, right: false);
      await tapContinue(tester);
    }
    expect(find.text('Acertou 0 de 10'), findsOneWidget);

    await tester.tap(find.text('Jogar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Pergunta 1 de 10'), findsOneWidget);
    expect(find.text('Acertou 0 de 10'), findsNothing);
    for (var i = 1; i <= 10; i++) {
      expect(aRowBoth.keys, contains(prompt(tester)));
      await answer(tester, right: true);
      await tapContinue(tester);
    }
    expect(find.text('Acertou 10 de 10'), findsOneWidget);
    expect(find.text('Errados'), findsNothing);
  });

  testWidgets('QUIZ-09 sair no meio mantém respostas', (tester) async {
    final db = await openQuiz(tester);
    final answered = <String>[];
    for (var i = 0; i < 3; i++) {
      answered.add((await answer(tester, right: i.isEven)).$1);
      await tapContinue(tester);
    }
    expect(find.text('Pergunta 4 de 10'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(KanaQuizPage), findsNothing);
    expect(find.byType(DecksPage), findsOneWidget);
    final saved = await attempts(tester, db);
    expect([for (final a in saved) a.kana], answered);
    expect([for (final a in saved) a.correct], [true, false, true]);
  });

  testWidgets('QUIZ-06 tela pergunta っ por palavra', (tester) async {
    const words = {'きって': 'kitte', 'がっこう': 'gakkou', 'ざっし': 'zasshi', 'いっぱい': 'ippai'};
    final both = {...words, for (final e in words.entries) e.value: e.key};
    final db = await openQuiz(tester, rowIds: {KanaChart.extraRowId});

    final p = prompt(tester);
    expect(both.keys, contains(p));
    expect(optionsOnScreen(tester).toSet(), words.containsKey(p) ? words.values.toSet() : words.keys.toSet());
    await choose(tester, both[p]!);

    expect(find.text('Certo!'), findsOneWidget);
    final saved = await attempts(tester, db);
    expect(saved.single.kana, 'っ');
    expect(saved.single.correct, isTrue);
  });

  testWidgets('QUIZ-07 quiz cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openQuiz(tester, script: KanaScript.katakana, rowIds: {KanaChart.extraRowId}, seed: 3);

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('Pergunta 1 de 10'))).brightness, Brightness.dark);
    expectDarkBackground(tester, find.text('Pergunta 1 de 10'), 'quiz de kana');
    for (final o in optionsOnScreen(tester)) {
      expect(tester.getRect(option(o)).right, lessThanOrEqualTo(360), reason: o);
    }
    await choose(tester, optionsOnScreen(tester).first);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Continuar'));
    expect(tester.getRect(find.text('Continuar')).right, lessThanOrEqualTo(360));
  });
}
