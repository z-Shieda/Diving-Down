import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/writing_canvas.dart';
import 'package:diving_down/ui/writing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth, selectedTab;
import 'lessons_page_test.dart' show loadTestPack;
import 'lobby_activities_test.dart' show activity;
import 'writing_canvas_test.dart' show painted;

/// Os rótulos das abas na barra visível, na ordem.
List<String> barLabels(WidgetTester tester) {
  final bar = navigationBar().evaluate().single.widget;
  return bar is NavigationBar
      ? [for (final d in bar.destinations) (d as NavigationDestination).label]
      : [for (final d in (bar as NavigationRail).destinations) (d.label as Text).data!];
}

void main() {
  setUp(resetPrefs);

  testWidgets('NAV-01 aba Escrever depois de Lições', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);

      expect(find.byType(platform == TargetPlatform.windows ? NavigationRail : NavigationBar), findsOneWidget);
      final labels = barLabels(tester);
      expect(labels.indexOf('Escrever'), labels.indexOf('Lições') + 1);
      expect(find.byType(WritingPage), findsNothing);

      await openTab(tester, HomeTab.writing);

      expect(selectedTab(tester), HomeTab.writing.index);
      expect(find.byType(WritingPage), findsOneWidget);
      expect(find.byType(WritingCanvas), findsOneWidget);
      expect(painted(tester), isEmpty);
    });
  });

  testWidgets('NAV-02 atalho do Início abre Escrever', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);
      await scrollLobbyTo(tester, activity('Escrever'));

      await tester.tap(activity('Escrever'));
      await tester.pumpAndSettle();

      expect(selectedTab(tester), HomeTab.writing.index);
      expect(find.byType(WritingPage), findsOneWidget);
      expect(find.byType(WritingCanvas), findsOneWidget);
    });
  });
}
