import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart' show scrollLobbyTo;
import 'app_harness.dart';
import 'home_shell_test.dart' show lobbyTotal, onBoth;
import 'lessons_page_test.dart' show loadTestPack;
import 'listening_pick_test.dart' show listenableDeck;
import 'lobby_activities_test.dart' show activity;
import 'lobby_today_test.dart' show progress;

ListeningPage page(WidgetTester tester) => tester.widget<ListeningPage>(find.byType(ListeningPage));

void main() {
  setUp(resetPrefs);

  testWidgets('OUVIR-20 atalho Ouvir pede o deck e abre a rodada', (tester) async {
    await onBoth(tester, (platform, db) async {
      await listenableDeck(db, 'Japonês N5', DeckLanguage.ja);
      await listenableDeck(db, 'Deck EN', DeckLanguage.en);
      await listenableDeck(db, 'Kanji', DeckLanguage.ja);
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);

      await scrollLobbyTo(tester, activity('Ouvir'));
      await tester.tap(activity('Ouvir'));
      await tester.pumpAndSettle();

      // A mesma escolha da rodada de fala: só os decks em japonês.
      final dialog = find.byType(SimpleDialog);
      expect(dialog, findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.text('Escolha o deck')), findsOneWidget);
      final options = tester.widgetList<SimpleDialogOption>(find.byType(SimpleDialogOption));
      expect([for (final o in options) (o.child as Text).data], ['Japonês N5', 'Kanji']);

      await tester.tap(find.widgetWithText(SimpleDialogOption, 'Kanji'));
      await tester.pumpAndSettle();

      expect(find.byType(ListeningPage), findsOneWidget);
      expect(page(tester).deck.name, 'Kanji');
      expect(find.text('Palavra 1 de 2'), findsOneWidget);
    });
  });

  testWidgets('OUVIR-17 revisão da rodada conta no Início', (tester) async {
    DateTime today() => DateTime(2026, 11, 23, 10);
    await onBoth(tester, (platform, db) async {
      // Dois cartões revisados há 30 dias: os dois estão na data hoje.
      final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
      for (final (front, back, reading) in [('先生', 'professor', 'せんせい'), ('水', 'água', 'みず')]) {
        final card = await CardService(db).add(deck.id, front, back, reading);
        await ReviewService(db, now: () => DateTime(2026, 10, 24, 10)).record(card.id, Grade.good);
      }
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack, now: today);

      // Antes: 2 para hoje, nenhum revisado.
      expect(lobbyTotal(tester), '2');
      expect(progress(tester), 0);

      await scrollLobbyTo(tester, activity('Ouvir'));
      await tester.tap(activity('Ouvir'));
      await tester.pumpAndSettle();
      expect(find.byType(ListeningPage), findsOneWidget);

      // Responde certo a 1ª palavra e volta ao Início.
      final back = page(tester).round.current.back;
      await tester.tap(find.descendant(of: find.byType(ListeningPage), matching: find.text(back)));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(ListeningPage), matching: find.byType(BackButton)));
      await tester.pumpAndSettle();
      expect(find.byType(ListeningPage), findsNothing);

      // Depois: 1 para hoje e 1 revisado (barra em 1 de 2), sem trocar de aba.
      await scrollLobbyTo(tester, find.byKey(const ValueKey('lobby-total')));
      expect(lobbyTotal(tester), '1');
      expect(progress(tester), 0.5);
    });
  });
}
