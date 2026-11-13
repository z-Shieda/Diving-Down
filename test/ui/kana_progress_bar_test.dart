import 'package:diving_down/data/database.dart';
import 'package:diving_down/ui/kana_progress_bar.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'kana_page_test.dart' show chooseSource, openKanaPage, quizAnswers;

/// A barra com o título [title].
Finder bar(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(KanaProgressBar));

Finder inBar(String title, Finder matching) => find.descendant(of: bar(title), matching: matching);

/// Hiragana com 2 Aprendidos (あ, い) e 3 Aprendendo (う, え, お) nos básicos, pelo quiz.
Future<AppDatabase> twoLearnedThreeLearning(WidgetTester tester) async {
  final db = openDb();
  for (final k in ['あ', 'い']) {
    await quizAnswers(tester, db, k, [true, true, true]);
  }
  for (final k in ['う', 'え', 'お']) {
    await quizAnswers(tester, db, k, [true]);
  }
  return db;
}

const groups = ['Geral', 'Básicos', 'Com ゛ e ゜', 'Combinações', 'Extras'];

void main() {
  setUp(resetPrefs);

  testWidgets('PROG-01 barras geral e por grupo com dois trechos', (tester) async {
    await openKanaPage(tester, await twoLearnedThreeLearning(tester));

    expect(find.byType(KanaProgressBar), findsNWidgets(5));
    for (final g in groups) {
      expect(bar(g), findsOneWidget, reason: g);
      expect(inBar(g, find.byKey(KanaProgressBar.learnedKey)), findsOneWidget, reason: g);
      expect(inBar(g, find.byKey(KanaProgressBar.learningKey)), findsOneWidget, reason: g);
    }
    // Ordem: geral, básicos, ゛゜, combinações, extras.
    final tops = [for (final g in groups) tester.getTopLeft(bar(g)).dy];
    expect(tops, orderedEquals([...tops]..sort()));

    // Trechos proporcionais ao total do grupo: 2/46 e 3/46 nos básicos, 2/105 e 3/105 na geral.
    for (final (g, total) in [('Básicos', 46), ('Geral', 105)]) {
      final width = tester.getSize(find.descendant(of: bar(g), matching: find.byType(LayoutBuilder))).width;
      final learned = tester.getSize(inBar(g, find.byKey(KanaProgressBar.learnedKey))).width;
      final learning = tester.getSize(inBar(g, find.byKey(KanaProgressBar.learningKey))).width;
      expect(learned, moreOrLessEquals(width * 2 / total, epsilon: 0.01), reason: g);
      expect(learning, moreOrLessEquals(width * 3 / total, epsilon: 0.01), reason: g);
    }
    // Grupo sem progresso: trechos vazios.
    expect(tester.getSize(inBar('Combinações', find.byKey(KanaProgressBar.learnedKey))).width, 0);
    expect(tester.getSize(inBar('Combinações', find.byKey(KanaProgressBar.learningKey))).width, 0);
  });

  testWidgets('PROG-02 texto da barra com contagens', (tester) async {
    await openKanaPage(tester, await twoLearnedThreeLearning(tester));

    expect(inBar('Básicos', find.text('2 aprendidos · 3 aprendendo · de 46')), findsOneWidget);
    expect(inBar('Geral', find.text('2 aprendidos · 3 aprendendo · de 105')), findsOneWidget);
    expect(inBar('Com ゛ e ゜', find.text('0 aprendidos · 0 aprendendo · de 25')), findsOneWidget);
    expect(inBar('Combinações', find.text('0 aprendidos · 0 aprendendo · de 33')), findsOneWidget);
    expect(inBar('Extras', find.text('0 aprendidos · 0 aprendendo · de 1')), findsOneWidget);

    await chooseSource(tester, 'Quiz');
    expect(inBar('Geral', find.text('2 aprendidos · 3 aprendendo · de 105')), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
    await tester.pumpAndSettle();
    expect(inBar('Geral', find.text('0 aprendidos · 0 aprendendo · de 127')), findsOneWidget);
    expect(inBar('Extras', find.text('0 aprendidos · 0 aprendendo · de 23')), findsOneWidget);
    await chooseSource(tester, 'Somados');
    expect(inBar('Geral', find.text('0 aprendidos · 0 aprendendo · de 127')), findsOneWidget);
  });

  testWidgets('PROG-04 visão revisão sem extras', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = await twoLearnedThreeLearning(tester);
    await quizAnswers(tester, db, 'っ', [true]);
    await openKanaPage(tester, db);
    expect(find.bySemanticsLabel('っ, Aprendendo'), findsOneWidget);

    await chooseSource(tester, 'Revisão');

    expect(find.byType(KanaProgressBar), findsNWidgets(4));
    expect(bar('Extras'), findsNothing);
    expect(inBar('Geral', find.text('0 aprendidos · 0 aprendendo · de 104')), findsOneWidget);
    expect(find.bySemanticsLabel('っ, Novo'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
    await tester.pumpAndSettle();
    expect(bar('Extras'), findsNothing);
    expect(inBar('Geral', find.text('0 aprendidos · 0 aprendendo · de 104')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('PROG-03 barras mudam com a fonte', (tester) async {
    await openKanaPage(tester, await twoLearnedThreeLearning(tester));
    expect(inBar('Básicos', find.text('2 aprendidos · 3 aprendendo · de 46')), findsOneWidget);

    await chooseSource(tester, 'Revisão');
    expect(inBar('Básicos', find.text('0 aprendidos · 0 aprendendo · de 46')), findsOneWidget);
    expect(tester.getSize(inBar('Básicos', find.byKey(KanaProgressBar.learnedKey))).width, 0);

    await chooseSource(tester, 'Quiz');
    expect(inBar('Básicos', find.text('2 aprendidos · 3 aprendendo · de 46')), findsOneWidget);
    expect(tester.getSize(inBar('Básicos', find.byKey(KanaProgressBar.learnedKey))).width, greaterThan(0));
  });
}
