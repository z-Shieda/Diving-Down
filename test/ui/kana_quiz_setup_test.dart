import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/ui/catalog_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/kana_quiz_setup_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'theme_test.dart' show expectDarkBackground;

/// O quadro de [script] do catálogo embutido.
Future<KanaChart> chartOf(WidgetTester tester, KanaScript script) async {
  final catalog = (await tester.runAsync(loadBundledCatalog))!;
  return KanaChart.build(script, catalog.decks.singleWhere((d) => d.id == script.catalogId));
}

/// Abre a escolha do quiz de [script] por cima da lista de decks; devolve o resultado da tela.
Future<(KanaChart, Future<Set<String>?>)> openSetup(WidgetTester tester, KanaScript script) async {
  await pumpApp(tester, openDb());
  final chart = await chartOf(tester, script);
  final result = Navigator.of(tester.element(find.byType(DecksPage)))
      .push<Set<String>>(MaterialPageRoute(builder: (_) => KanaQuizSetupPage(chart: chart)));
  await tester.pumpAndSettle();
  return (chart, result);
}

Finder rowTile(String id) => find.byKey(ValueKey('kana-quiz-row:$id'));
Finder groupTile(KanaGroup g) => find.byKey(ValueKey('kana-quiz-group:${g.name}'));
Finder get startButton => find.widgetWithText(FilledButton, 'Começar');

bool? checked(WidgetTester tester, Finder tile) => tester.widget<CheckboxListTile>(tile).value;

Future<void> tapTile(WidgetTester tester, Finder tile) async {
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('QUIZ-01 escolha mostra grupos e linhas', (tester) async {
    final (chart, _) = await openSetup(tester, KanaScript.hiragana);

    expect(find.text('Escolha o que treinar'), findsOneWidget);
    expect(find.text('Marcar todo o grupo'), findsNWidgets(4));
    double top(Finder f) => tester.getTopLeft(f).dy;
    final headings = ['Básicos', 'Com ゛ e ゜', 'Combinações'];
    for (var i = 0; i < headings.length; i++) {
      expect(find.text(headings[i]), findsOneWidget);
    }
    // Cada linha do alfabeto, com o rótulo do quadro, sob o título do seu grupo.
    final groupTop = {
      for (final (i, g) in [KanaGroup.basic, KanaGroup.voiced, KanaGroup.combo].indexed) g: top(find.text(headings[i])),
      KanaGroup.extra: top(groupTile(KanaGroup.extra)),
    };
    expect(chart.rows, hasLength(28)); // 11 básicas, 5 de ゛゜, 11 combinações e Extras
    for (final row in chart.rows) {
      expect(rowTile(row.id), findsOneWidget, reason: row.id);
      final label = row.id == KanaChart.extraRowId ? 'Extras' : row.label;
      expect(find.descendant(of: rowTile(row.id), matching: find.text(label)), findsOneWidget, reason: label);
      expect(top(rowTile(row.id)), greaterThan(groupTop[row.group]!), reason: label);
      final next = KanaGroup.values.indexOf(row.group) + 1;
      if (next < KanaGroup.values.length) {
        expect(top(rowTile(row.id)), lessThan(groupTop[KanaGroup.values[next]]!), reason: label);
      }
    }
    for (final label in ['あ行', 'か行', 'わ行', 'ん行', 'が行', 'ぱ行', 'きゃ行', 'ぴゃ行']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }

    // "Marcar todo o grupo" marca só as linhas do grupo; de novo, desmarca.
    await tapTile(tester, groupTile(KanaGroup.voiced));
    for (final row in chart.rows) {
      expect(checked(tester, rowTile(row.id)), row.group == KanaGroup.voiced, reason: row.id);
    }
    expect(checked(tester, groupTile(KanaGroup.voiced)), isTrue);
    expect(checked(tester, groupTile(KanaGroup.basic)), isFalse);
    await tapTile(tester, groupTile(KanaGroup.voiced));
    expect(chart.rows.where((r) => checked(tester, rowTile(r.id))!), isEmpty);
  });

  testWidgets('QUIZ-01 escolha do katakana mostra as linhas do katakana', (tester) async {
    final (chart, _) = await openSetup(tester, KanaScript.katakana);

    for (final row in chart.rows) {
      expect(rowTile(row.id), findsOneWidget, reason: row.id);
    }
    expect(find.text('ア行'), findsOneWidget);
    expect(find.text('ピャ行'), findsOneWidget);
    expect(find.text('あ行'), findsNothing);
  });

  testWidgets('QUIZ-02 Começar desativado sem marcação', (tester) async {
    final (_, result) = await openSetup(tester, KanaScript.hiragana);
    expect(tester.widget<FilledButton>(startButton).onPressed, isNull);

    await tapTile(tester, rowTile('あ'));
    expect(checked(tester, rowTile('あ')), isTrue);
    expect(checked(tester, groupTile(KanaGroup.basic)), isNull);
    expect(tester.widget<FilledButton>(startButton).onPressed, isNotNull);

    await tapTile(tester, rowTile('あ'));
    expect(tester.widget<FilledButton>(startButton).onPressed, isNull);

    await tapTile(tester, rowTile('か'));
    await tapTile(tester, rowTile(KanaChart.extraRowId));
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    expect(find.byType(KanaQuizSetupPage), findsNothing);
    expect(await result, {'か', KanaChart.extraRowId});
  });

  testWidgets('QUIZ-01 escolha cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (chart, _) = await openSetup(tester, KanaScript.katakana);

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('Escolha o que treinar'))).brightness, Brightness.dark);
    expectDarkBackground(tester, find.text('Básicos'), 'escolha do quiz');
    for (final row in chart.rows) {
      await tester.ensureVisible(rowTile(row.id));
      expect(tester.getRect(rowTile(row.id)).right, lessThanOrEqualTo(360), reason: row.id);
    }
    expect(tester.getRect(startButton).right, lessThanOrEqualTo(360));
    expect(tester.getRect(startButton).bottom, lessThanOrEqualTo(640));
    expect(tester.takeException(), isNull);
  });
}
