import 'package:diving_down/ui/kana_page.dart';
import 'package:diving_down/ui/kana_progress_bar.dart';
import 'package:diving_down/ui/kana_quiz_page.dart';
import 'package:diving_down/ui/kana_quiz_setup_page.dart';
import 'package:diving_down/ui/review_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'kana_deck_banner_test.dart' show addCatalogDeck;
import 'kana_nav_test.dart' show tapKanaButton, withoutNetwork;
import 'kana_page_test.dart' show chooseSource, openKanaPage;
import 'kana_progress_bar_test.dart' show inBar;
import 'kana_quiz_page_test.dart' show answer, tapContinue;
import 'kana_quiz_setup_test.dart' show rowTile, startButton, tapTile;

Finder get quizButton => find.byIcon(Icons.quiz);

/// Na tela de kana: "Quiz", marca あ行, "Começar" e responde às 10 perguntas certo.
Future<void> playARow(WidgetTester tester) async {
  await tester.tap(quizButton);
  await tester.pumpAndSettle();
  await tapTile(tester, rowTile('あ'));
  await tester.tap(startButton);
  await tester.pumpAndSettle();
  for (var i = 0; i < 10; i++) {
    await answer(tester, right: true);
    await tapContinue(tester);
  }
  expect(find.text('Acertou 10 de 10'), findsOneWidget);
}

void main() {
  setUp(resetPrefs);

  testWidgets('QUIZ-01 Quiz abre a escolha do alfabeto da aba', (tester) async {
    await openKanaPage(tester, openDb());
    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
    await tester.pumpAndSettle();

    await tester.tap(quizButton);
    await tester.pumpAndSettle();

    expect(find.byType(KanaQuizSetupPage), findsOneWidget);
    expect(find.text('Escolha o que treinar'), findsOneWidget);
    expect(find.text('ア行'), findsOneWidget);
    expect(find.text('あ行'), findsNothing);
    expect(find.text('Marcar todo o grupo'), findsNWidgets(4));

    // Voltar sem começar não abre a rodada.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(KanaQuizPage), findsNothing);
    expect(find.byType(KanaPage), findsOneWidget);
  });

  testWidgets('PROG-06 volta do quiz com estado novo', (tester) async {
    final semantics = tester.ensureSemantics();
    await openKanaPage(tester, openDb());
    expect(find.bySemanticsLabel('あ, a, Novo'), findsOneWidget);
    expect(inBar('Básicos', find.text('0 aprendidos · 0 aprendendo · de 46')), findsOneWidget);

    await playARow(tester);
    await tester.tap(find.text('Voltar'));
    await tester.pump();
    await waitFor(tester, find.bySemanticsLabel('あ, a, Aprendendo'));

    expect(find.byType(KanaPage), findsOneWidget);
    for (final (k, r) in [('い', 'i'), ('う', 'u'), ('え', 'e'), ('お', 'o')]) {
      expect(find.bySemanticsLabel('$k, $r, Aprendendo'), findsOneWidget, reason: k);
    }
    expect(inBar('Básicos', find.text('0 aprendidos · 5 aprendendo · de 46')), findsOneWidget);
    expect(inBar('Geral', find.text('0 aprendidos · 5 aprendendo · de 105')), findsOneWidget);
    expect(tester.getSize(inBar('Básicos', find.byKey(KanaProgressBar.learningKey))).width, greaterThan(0));
    semantics.dispose();
  });

  testWidgets('PROG-06 depois de revisar o deck o estado da revisão aparece', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = openDb();
    await addCatalogDeck(tester, db, 'hiragana', 'Hiragana');
    await openKanaPage(tester, db);
    await chooseSource(tester, 'Revisão');
    expect(inBar('Geral', find.text('0 aprendidos · 0 aprendendo · de 104')), findsOneWidget);

    await tester.tap(find.text('Revisar deck'));
    await tester.pumpAndSettle();
    final cards = (await tester.runAsync(() => db.select(db.cards).get()))!;
    final reviewed = cards
        .map((c) => c.front)
        .firstWhere((f) => find.descendant(of: find.byType(ReviewPage), matching: find.text(f)).evaluate().isNotEmpty);
    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bom'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await waitFor(tester, find.text('0 aprendidos · 1 aprendendo · de 104'));

    expect(find.byType(KanaPage), findsOneWidget);
    final romaji = cards.firstWhere((c) => c.front == reviewed).back;
    expect(find.bySemanticsLabel('$reviewed, $romaji, Aprendendo'), findsOneWidget);
    expect(inBar('Geral', find.text('0 aprendidos · 1 aprendendo · de 104')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('NAV-03 tela de kana e quiz sem rede', (tester) async {
    final network = withoutNetwork();
    final db = openDb();
    await pumpApp(tester, db);

    await tapKanaButton(tester);
    await playARow(tester);
    await tester.tap(find.text('Voltar'));
    await tester.pump();
    await waitFor(tester, find.text('0 aprendidos · 5 aprendendo · de 46'));

    expect(tester.takeException(), isNull);
    expect(network.attempts, 0);
    expect((await tester.runAsync(() => db.select(db.kanaQuizAttempts).get()))!, hasLength(10));
  });
}
