import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/kanji_of_day.dart';
import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/kana_page.dart';
import 'package:diving_down/ui/kana_quiz_page.dart';
import 'package:diving_down/ui/kana_quiz_setup_page.dart';
import 'package:diving_down/ui/lessons_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart' show scrollLobbyTo;
import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'deck_actions_test.dart' show speakableDeck;
import 'home_shell_test.dart' show deckWithCards, expectHome, onBoth, selectedTab;
import 'lessons_page_test.dart' show loadTestPack;
import 'lobby_kanji_test.dart' show basicKanji, inCard, kanjiCard;

const activities = ['Lições', 'Kana', 'Quiz de kana', 'Rodada de fala'];

final section = find.byKey(const ValueKey('lobby-activities'));

/// O atalho [label] da seção de atividades.
Finder activity(String label) => find.descendant(of: section, matching: find.text(label));

Future<void> pumpLobby(WidgetTester tester, AppDatabase db) =>
    pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);

/// Toca no atalho [label] sem esperar o fim (telas que leem asset de verdade).
Future<void> tapActivity(WidgetTester tester, String label) async {
  await scrollLobbyTo(tester, activity(label));
  await tester.tap(activity(label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// As quatro atividades aparecem: duas por linha no celular, uma linha no Windows.
Future<void> expectActivities(WidgetTester tester, TargetPlatform platform) async {
  await scrollLobbyTo(tester, section);
  for (final label in activities) {
    expect(activity(label), findsOneWidget, reason: label);
  }
  final at = [for (final label in activities) tester.getTopLeft(activity(label))];
  if (platform == TargetPlatform.windows) {
    expect({for (final p in at) p.dy}.length, 1);
    expect([for (final p in at) p.dx], [...[for (final p in at) p.dx]]..sort());
  } else {
    expect(at[0].dy, at[1].dy);
    expect(at[2].dy, at[3].dy);
    expect(at[2].dy, greaterThan(at[0].dy));
    expect(at[0].dx, lessThan(at[1].dx));
    expect(at[2].dx, lessThan(at[3].dx));
  }
}

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-20 lobby mostra as quatro atividades', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await pumpLobby(tester, db);

      await expectActivities(tester, platform);
    });
  });

  testWidgets('LOBBY-21 atalhos de Lições e Kana trocam de aba', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);

      await tapActivity(tester, 'Lições');
      expect(selectedTab(tester), HomeTab.lessons.index);
      expect(find.byType(LessonsPage), findsOneWidget);
      // É a aba, não uma tela por cima: a barra continua visível.
      expect(find.byType(platform == TargetPlatform.windows ? NavigationRail : NavigationBar), findsOneWidget);

      await tester.tap(find.text('Início'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expectHome(tester);

      await tapActivity(tester, 'Kana');
      expect(selectedTab(tester), HomeTab.kana.index);
      expect(find.byType(KanaPage), findsOneWidget);
      expect(find.byType(platform == TargetPlatform.windows ? NavigationRail : NavigationBar), findsOneWidget);
    });
  });

  testWidgets('LOBBY-22 Quiz de kana abre a escolha de linhas', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);

      await scrollLobbyTo(tester, activity('Quiz de kana'));

      await tester.tap(activity('Quiz de kana'));
      await tester.pump();
      await waitFor(tester, find.byType(KanaQuizSetupPage));

      expect(find.text('Escolha o que treinar'), findsOneWidget);
      expect(tester.widget<KanaQuizSetupPage>(find.byType(KanaQuizSetupPage)).chart.script, KanaScript.hiragana);

      // Marcar um grupo e começar abre o quiz com essas linhas.
      await tester.tap(find.byKey(const ValueKey('kana-quiz-group:basic')));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Começar'));
      await tester.pumpAndSettle();
      expect(find.byType(KanaQuizPage), findsOneWidget);
    });
  });

  testWidgets('LOBBY-23 um deck japonês abre a rodada direto', (tester) async {
    await onBoth(tester, (platform, db) async {
      await speakableDeck(db, 'Deck EN', DeckLanguage.en);
      await speakableDeck(db, 'Japonês N5', DeckLanguage.ja);
      await pumpLobby(tester, db);

      await scrollLobbyTo(tester, activity('Rodada de fala'));

      await tester.tap(activity('Rodada de fala'));
      await tester.pump();
      await waitFor(tester, find.byType(SpeakingPage));

      expect(find.byType(SimpleDialog), findsNothing);
      expect(tester.widget<SpeakingPage>(find.byType(SpeakingPage)).deck.name, 'Japonês N5');
    });
  });

  testWidgets('LOBBY-24 vários decks japoneses pedem a escolha', (tester) async {
    await onBoth(tester, (platform, db) async {
      await speakableDeck(db, 'Japonês N5', DeckLanguage.ja);
      await speakableDeck(db, 'Deck EN', DeckLanguage.en);
      await speakableDeck(db, 'Kanji', DeckLanguage.ja);
      await pumpLobby(tester, db);

      await scrollLobbyTo(tester, activity('Rodada de fala'));

      await tester.tap(activity('Rodada de fala'));
      await tester.pumpAndSettle();

      final dialog = find.byType(SimpleDialog);
      expect(dialog, findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.text('Escolha o deck')), findsOneWidget);
      final options = tester.widgetList<SimpleDialogOption>(find.byType(SimpleDialogOption));
      expect([for (final o in options) (o.child as Text).data], ['Japonês N5', 'Kanji']);

      await tester.tap(find.widgetWithText(SimpleDialogOption, 'Kanji'));
      await tester.pump();
      await waitFor(tester, find.byType(SpeakingPage));
      expect(tester.widget<SpeakingPage>(find.byType(SpeakingPage)).deck.name, 'Kanji');
    });
  });

  testWidgets('LOBBY-25 sem deck japonês avisa e não abre a rodada', (tester) async {
    await onBoth(tester, (platform, db) async {
      await speakableDeck(db, 'Deck EN', DeckLanguage.en);
      await pumpLobby(tester, db);

      await scrollLobbyTo(tester, activity('Rodada de fala'));

      await tester.tap(activity('Rodada de fala'));
      await tester.pumpAndSettle();

      expect(find.text('Crie ou importe um deck em japonês para usar a rodada de fala.'), findsOneWidget);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(SpeakingPage), findsNothing);
    });

    // Sem nenhum deck, o mesmo aviso.
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);

      await scrollLobbyTo(tester, activity('Rodada de fala'));

      await tester.tap(activity('Rodada de fala'));
      await tester.pumpAndSettle();

      expect(find.text('Crie ou importe um deck em japonês para usar a rodada de fala.'), findsOneWidget);
      expect(find.byType(SpeakingPage), findsNothing);
    });
  });

  testWidgets('OUVIR-19 atalho Ouvir no Windows e no Android', (tester) async {
    const all = ['Lições', 'Kana', 'Quiz de kana', 'Rodada de fala', 'Escrever', 'Ouvir'];
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await pumpLobby(tester, db);
      await scrollLobbyTo(tester, activity('Ouvir'));

      // O atalho existe, com o fone, junto dos outros cinco.
      expect(activity('Ouvir'), findsOneWidget);
      final tile = find.ancestor(of: activity('Ouvir'), matching: find.byType(InkWell)).first;
      expect(find.descendant(of: tile, matching: find.byIcon(Icons.headphones_outlined)), findsOneWidget);
      for (final label in all) {
        expect(activity(label), findsOneWidget, reason: label);
      }

      final at = [for (final label in all) tester.getTopLeft(activity(label))];
      if (platform == TargetPlatform.windows) {
        // Na ordem de leitura, com Ouvir por último: à direita do anterior na mesma
        // linha, ou numa linha abaixo (DIG-29 troca a linha única por 4 e 3).
        for (var i = 1; i < at.length; i++) {
          final next = at[i].dy == at[i - 1].dy ? at[i].dx > at[i - 1].dx : at[i].dy > at[i - 1].dy;
          expect(next, isTrue, reason: all[i]);
        }
      } else {
        // Três linhas de dois: (Lições, Kana), (Quiz, Fala), (Escrever, Ouvir).
        for (final i in [0, 2, 4]) {
          expect(at[i].dy, at[i + 1].dy, reason: all[i]);
          expect(at[i].dx, lessThan(at[i + 1].dx), reason: all[i]);
        }
        expect(at[2].dy, greaterThan(at[0].dy));
        expect(at[4].dy, greaterThan(at[2].dy));
        expect({at[0].dx, at[2].dx, at[4].dx}.length, 1);
        expect({at[1].dx, at[3].dx, at[5].dx}.length, 1);
      }
    });
  });

  testWidgets('LOBBY-30 sem decks mantém atividades e kanji do dia', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);

      // O kanji do dia aparece sem decks, com o kanji de hoje.
      await waitFor(tester, kanjiCard);
      expect(inCard(KanjiOfDay.pick(basicKanji, DateTime.now()).kanji), findsOneWidget);
      expect(find.text('Boas-vindas! Por onde você quer começar?'), findsOneWidget);
      await expectActivities(tester, platform);
      // As atividades funcionam sem decks.
      await tapActivity(tester, 'Kana');
      expect(find.byType(KanaPage), findsOneWidget);
    });
  });
}
