import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/lobby_activities.dart';
import 'package:diving_down/ui/typing_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/navigation.dart' show scrollLobbyTo;
import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'home_shell_test.dart' show deckWithCards, lobbyTotal, on, onBoth;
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

/// Deck [name] em [language] com 今日 e 水 revisados há 30 dias: os dois na data hoje.
Future<void> _dueDeck(AppDatabase db, String name, DeckLanguage language) async {
  final deck = await DeckService(db).create(name, language);
  for (final (front, back, reading) in [('今日', 'hoje', 'きょう'), ('水', 'água', 'みず')]) {
    final card = await CardService(db).add(deck.id, front, back, reading);
    await ReviewService(db, now: () => DateTime(2026, 10, 24, 10)).record(card.id, Grade.good);
  }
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

  testWidgets('T12 Digitar no Windows fica por último', (tester) async {
    await on(TargetPlatform.windows, () async {
      await _pumpActivities(tester, () {});
      // Na ordem de leitura: à direita do anterior na mesma linha, ou numa linha abaixo (DIG-29).
      final at = [for (final label in _all) tester.getTopLeft(activity(label))];
      for (var i = 1; i < at.length; i++) {
        final next = at[i].dy == at[i - 1].dy ? at[i].dx > at[i - 1].dx : at[i].dy > at[i - 1].dy;
        expect(next, isTrue, reason: _all[i]);
      }
      final tile = find.ancestor(of: activity('Digitar'), matching: find.byType(InkWell)).first;
      expect(find.descendant(of: tile, matching: find.byIcon(Icons.keyboard_outlined)), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('DIG-29 Windows atalhos sem quebrar palavra', (tester) async {
    await on(TargetPlatform.windows, () async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final layouts = <Size, int>{};
      for (final size in [const Size(1280, 720), const Size(1920, 1080), const Size(2560, 1440)]) {
        tester.view.physicalSize = size;
        await pumpApp(tester, openDb(), startTab: null, loadLessonPack: loadTestPack);
        await scrollLobbyTo(tester, activity('Digitar'));
        for (final label in _all) {
          // Cada palavra do nome fica inteira numa linha só.
          final text = tester.renderObject<RenderParagraph>(activity(label));
          var start = 0;
          for (final word in label.split(' ')) {
            final boxes = text.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + word.length));
            expect({for (final box in boxes) box.top}, hasLength(1), reason: '$size: "$word" de "$label"');
            start += word.length + 1;
          }
        }
        // Uma linha de 7 ou duas linhas, 4 e 3, na ordem.
        final at = [for (final label in _all) tester.getTopLeft(activity(label))];
        final rows = [
          for (final y in {for (final p in at) p.dy}) [for (var i = 0; i < at.length; i++) if (at[i].dy == y) _all[i]],
        ];
        expect(rows, anyOf(equals([_all]), equals([_all.sublist(0, 4), _all.sublist(4)])), reason: '$size');
        for (final row in rows) {
          final xs = [for (final label in row) at[_all.indexOf(label)].dx];
          expect(xs, orderedEquals([...xs]..sort()), reason: '$size: $row');
        }
        layouts[size] = rows.length;
        await tester.pumpWidget(const SizedBox());
      }
      // Os dois ramos são exercidos: 4 e 3 (1280×720) e uma linha (2560×1440).
      expect(layouts.values.toSet(), {1, 2}, reason: '$layouts');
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

  testWidgets('DIG-21 atalho Digitar pede o deck e abre a rodada', (tester) async {
    DateTime today() => DateTime(2026, 11, 23, 10);
    await onBoth(tester, (platform, db) async {
      await _dueDeck(db, 'Japonês N5', DeckLanguage.ja);
      await _dueDeck(db, 'Deck EN', DeckLanguage.en);
      await _dueDeck(db, 'Kanji', DeckLanguage.ja);
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack, now: today);
      // Antes: 6 para hoje (2 em cada deck).
      expect(lobbyTotal(tester), '6');

      await scrollLobbyTo(tester, activity('Digitar'));
      await tester.tap(activity('Digitar'));
      await tester.pumpAndSettle();

      // Só os decks em japonês, para escolher.
      final dialog = find.byType(SimpleDialog);
      expect(find.descendant(of: dialog, matching: find.text('Escolha o deck')), findsOneWidget);
      final options = tester.widgetList<SimpleDialogOption>(find.byType(SimpleDialogOption));
      expect([for (final o in options) (o.child as Text).data], ['Japonês N5', 'Kanji']);
      await tester.tap(find.widgetWithText(SimpleDialogOption, 'Kanji'));
      await tester.pumpAndSettle();

      final page = tester.widget<TypingPage>(find.byType(TypingPage));
      expect(page.deck.name, 'Kanji');
      expect(find.text('Palavra 1 de 2'), findsOneWidget);

      // Acerta a 1ª palavra (na data: grava Bom) e volta ao Início.
      await tester.enterText(find.byKey(const Key('type-field')), page.round.answersFor(page.round.current).first);
      await tester.pump();
      await tester.tap(find.byKey(const Key('type-check')));
      await tester.pumpAndSettle();
      expect(page.round.currentAnswer?.correct, isTrue);
      await tester.tap(find.descendant(of: find.byType(TypingPage), matching: find.byType(BackButton)));
      await tester.pumpAndSettle();
      expect(find.byType(TypingPage), findsNothing);

      // O Início relê os decks: 5 para hoje, sem trocar de aba.
      await scrollLobbyTo(tester, find.byKey(const ValueKey('lobby-total')));
      expect(lobbyTotal(tester), '5');
    });
  });
}
