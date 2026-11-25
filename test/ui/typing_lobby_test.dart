import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/lobby_activities.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'home_shell_test.dart' show deckWithCards, on;
import 'lessons_page_test.dart' show loadTestPack;
import 'lobby_activities_test.dart' show activity;

/// Os sete atalhos, na ordem.
const _all = ['Lições', 'Kana', 'Quiz de kana', 'Rodada de fala', 'Escrever', 'Ouvir', 'Digitar'];

/// Só os atalhos, com [onType] no "Digitar".
Future<void> _pumpActivities(WidgetTester tester, VoidCallback onType) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: LobbyActivities(
          onLessons: () {},
          onKana: () {},
          onKanaQuiz: () {},
          onSpeak: () {},
          onWriting: () {},
          onListen: () {},
          onType: onType,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  // DIG-23 substitui o OUVIR-21 (decisão "7º atalho, 4 linhas"):
  // com o 7º atalho, "Meus decks" pode ficar abaixo da dobra.
  testWidgets('DIG-23 celular com 7 atalhos em 2-2-2-1', (tester) async {
    await on(TargetPlatform.android, () async {
      final db = openDb();
      SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'pack:3'});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (name, cards) in [('Kanji básicos', 3), ('Hiragana', 2), ('Lições', 1), ('Katakana', 0)]) {
        await deckWithCards(db, name, cards);
      }
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);
      await waitFor(tester, find.byKey(const ValueKey('lobby-kanji')));

      for (final label in _all) {
        expect(activity(label), findsOneWidget, reason: label);
      }
      final at = [for (final label in _all) tester.getTopLeft(activity(label))];
      // Três linhas de dois: (Lições, Kana), (Quiz, Fala), (Escrever, Ouvir).
      for (final i in [0, 2, 4]) {
        expect(at[i].dy, at[i + 1].dy, reason: _all[i]);
        expect(at[i].dx, lessThan(at[i + 1].dx), reason: _all[i]);
      }
      expect(at[2].dy, greaterThan(at[0].dy));
      expect(at[4].dy, greaterThan(at[2].dy));
      // "Digitar" sozinho na 4ª linha, alinhado à esquerda com a coluna da esquerda.
      expect(at[6].dy, greaterThan(at[4].dy));
      expect(at[6].dx, at[4].dx);
      final rows = {for (final p in at) p.dy};
      expect(rows, hasLength(4));
      expect([for (final y in rows) at.where((p) => p.dy == y).length], [2, 2, 2, 1]);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('T12 Digitar no Windows fica por último na linha única', (tester) async {
    await on(TargetPlatform.windows, () async {
      await _pumpActivities(tester, () {});
      final at = [for (final label in _all) tester.getTopLeft(activity(label))];
      expect({for (final p in at) p.dy}, hasLength(1));
      for (var i = 1; i < at.length; i++) {
        expect(at[i].dx, greaterThan(at[i - 1].dx), reason: _all[i]);
      }
      final tile = find.ancestor(of: activity('Digitar'), matching: find.byType(InkWell)).first;
      expect(find.descendant(of: tile, matching: find.byIcon(Icons.keyboard_outlined)), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('T12 tocar Digitar chama onType', (tester) async {
    await on(TargetPlatform.android, () async {
      var taps = 0;
      await _pumpActivities(tester, () => taps++);
      await tester.tap(activity('Digitar'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
