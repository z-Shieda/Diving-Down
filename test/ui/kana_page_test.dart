import 'dart:async';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/kana/kana_status.dart';
import 'package:diving_down/ui/catalog_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/kana_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;

/// Abre a tela de kana por cima da lista de decks; com [wait], espera o quadro.
Future<void> openKanaPage(
  WidgetTester tester,
  AppDatabase db, {
  CatalogLoader loadCatalog = loadBundledCatalog,
  bool wait = true,
}) async {
  await pumpApp(tester, db);
  await pushKanaPage(tester, db, loadCatalog: loadCatalog, wait: wait);
}

/// Abre a tela de kana por cima da lista de decks já aberta.
Future<void> pushKanaPage(
  WidgetTester tester,
  AppDatabase db, {
  CatalogLoader loadCatalog = loadBundledCatalog,
  bool wait = true,
}) async {
  final decks = tester.widget<DecksPage>(find.byType(DecksPage));
  Navigator.of(tester.element(find.byType(DecksPage))).push(MaterialPageRoute<void>(
    builder: (_) => KanaPage(db: db, reading: decks.reading, loadCatalog: loadCatalog),
  ));
  await tester.pump();
  if (wait) await waitFor(tester, find.byType(SegmentedButton<KanaSource>));
}

/// Grava respostas do quiz para [kana], uma por dia a partir de 1/11/2026.
Future<void> quizAnswers(WidgetTester tester, AppDatabase db, String kana, List<bool> results) async {
  await tester.runAsync(() async {
    for (final (i, correct) in results.indexed) {
      await db.into(db.kanaQuizAttempts).insert(KanaQuizAttemptsCompanion.insert(
            kana: kana,
            correct: correct,
            answeredAt: DateTime(2026, 11, 1 + i, 10),
          ));
    }
  });
}

/// Toca numa opção do seletor de fonte.
Future<void> chooseSource(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(SegmentedButton<KanaSource>), matching: find.text(label)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('PROG-05 abre em Somados', (tester) async {
    final semantics = tester.ensureSemantics();
    await openKanaPage(tester, openDb());

    expect(find.text('Kana'), findsOneWidget);
    final tabs = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabs.controller!.index, 0);
    expect(find.descendant(of: find.byType(TabBar), matching: find.text('Hiragana')), findsOneWidget);
    expect(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')), findsOneWidget);
    expect(tester.widget<SegmentedButton<KanaSource>>(find.byType(SegmentedButton<KanaSource>)).selected,
        {KanaSource.combined});
    for (final label in ['Somados', 'Revisão', 'Quiz']) {
      expect(find.descendant(of: find.byType(SegmentedButton<KanaSource>), matching: find.text(label)),
          findsOneWidget, reason: label);
    }
    // A aba aberta é a do hiragana.
    expect(find.bySemanticsLabel('あ, a, Novo'), findsOneWidget);
    expect(find.bySemanticsLabel('ア, a, Novo'), findsNothing);
    semantics.dispose();
  });

  testWidgets('BOARD-06 indicador enquanto carrega', (tester) async {
    final catalog = Completer<Catalog>();
    await openKanaPage(tester, openDb(), loadCatalog: () => catalog.future, wait: false);
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(SegmentedButton<KanaSource>), findsNothing);
    expect(find.text('あ'), findsNothing);

    catalog.complete(loadBundledCatalog());
    await waitFor(tester, find.text('あ'));
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('PROG-03 trocar a fonte recalcula', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = openDb();
    // あ Aprendido no quiz (3 dias de acerto) e Novo na revisão (sem deck).
    await quizAnswers(tester, db, 'あ', [true, true, true]);
    await openKanaPage(tester, db);

    expect(find.bySemanticsLabel('あ, a, Aprendido'), findsOneWidget);

    await chooseSource(tester, 'Revisão');
    expect(find.bySemanticsLabel('あ, a, Novo'), findsOneWidget);
    expect(find.bySemanticsLabel('あ, a, Aprendido'), findsNothing);

    await chooseSource(tester, 'Quiz');
    expect(find.bySemanticsLabel('あ, a, Aprendido'), findsOneWidget);

    await chooseSource(tester, 'Somados');
    expect(find.bySemanticsLabel('あ, a, Aprendido'), findsOneWidget);
    semantics.dispose();
  });
}
