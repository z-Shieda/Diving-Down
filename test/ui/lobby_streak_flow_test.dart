import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/lobby_page.dart';
import 'package:diving_down/ui/stats_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart' show scrollLobbyTo;
import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards, onBoth;
import 'lobby_review_test.dart' show finishReview, tapReview;
import 'lobby_today_test.dart' show reviewButton;

/// O cartão da sequência no Início.
final streakCard = find.byKey(const ValueKey('lobby-streak'));

Finder inStreak(String text) => find.descendant(of: streakCard, matching: find.text(text));

const keepText = 'Estude hoje para manter a sequência';

/// Uma revisão "Bom" de [card] no instante [at].
Future<void> reviewAt(AppDatabase db, int card, DateTime at) =>
    ReviewService(db, now: () => at).record(card, Grade.good);

void main() {
  setUp(resetPrefs);

  final today = DateTime(2026, 11, 20, 10);
  DateTime daysAgo(int n) => DateTime(today.year, today.month, today.day - n, 9);

  testWidgets('SEQ-06 cartão do Início com sequência e recorde', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      final card = (await db.select(db.cards).get()).first.id;
      // Recorde antigo de 4 dias; sequência atual de 2 dias terminando hoje.
      for (final n in [20, 19, 18, 17, 1, 0]) {
        await reviewAt(db, card, daysAgo(n));
      }
      await pumpApp(tester, db, startTab: null, now: () => today);
      await scrollLobbyTo(tester, streakCard);

      expect(inStreak('2 dias seguidos'), findsOneWidget, reason: '$platform');
      expect(inStreak('Recorde: 4 dias'), findsOneWidget, reason: '$platform');
    });
  });

  testWidgets('SEQ-07 aviso de manter só sem estudo hoje', (tester) async {
    // Estudou ontem e anteontem, hoje não: sequência 2 e o aviso.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      final card = (await db.select(db.cards).get()).first.id;
      for (final n in [2, 1]) {
        await reviewAt(db, card, daysAgo(n));
      }
      await pumpApp(tester, db, startTab: null, now: () => today);
      await scrollLobbyTo(tester, streakCard);

      expect(inStreak('2 dias seguidos'), findsOneWidget, reason: '$platform');
      expect(inStreak(keepText), findsOneWidget, reason: '$platform');
    });

    // Já estudou hoje: sem aviso.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      final card = (await db.select(db.cards).get()).first.id;
      for (final n in [1, 0]) {
        await reviewAt(db, card, daysAgo(n));
      }
      await pumpApp(tester, db, startTab: null, now: () => today);
      await scrollLobbyTo(tester, streakCard);

      expect(inStreak('2 dias seguidos'), findsOneWidget, reason: '$platform');
      expect(inStreak(keepText), findsNothing, reason: '$platform');
    });

    // Sem sequência (último estudo há 3 dias): sem aviso.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      final card = (await db.select(db.cards).get()).first.id;
      await reviewAt(db, card, daysAgo(3));
      await pumpApp(tester, db, startTab: null, now: () => today);
      await scrollLobbyTo(tester, streakCard);

      expect(inStreak('0 dias seguidos'), findsOneWidget, reason: '$platform');
      expect(inStreak('Recorde: 1 dia'), findsOneWidget, reason: '$platform');
      expect(inStreak(keepText), findsNothing, reason: '$platform');
    });
  });

  testWidgets('SEQ-08 volta ao Início atualiza a sequência', (tester) async {
    await onBoth(tester, (platform, db) async {
      // Um cartão revisado nos 3 dias até ontem e um cartão novo para hoje.
      await deckWithCards(db, 'Hiragana', 2);
      final card = (await db.select(db.cards).get()).first.id;
      for (final n in [3, 2, 1]) {
        await reviewAt(db, card, daysAgo(n));
      }
      await pumpApp(tester, db, startTab: null, now: () => today);
      await scrollLobbyTo(tester, streakCard);
      expect(inStreak('3 dias seguidos'), findsOneWidget, reason: '$platform');
      expect(inStreak(keepText), findsOneWidget, reason: '$platform');

      // Revisa hoje pelo "Revisar" do Início e volta ao Início.
      await scrollLobbyTo(tester, reviewButton);
      await tapReview(tester);
      await finishReview(tester);
      expect(find.byType(LobbyPage), findsOneWidget);

      await scrollLobbyTo(tester, streakCard);
      expect(inStreak('4 dias seguidos'), findsOneWidget, reason: '$platform');
      expect(inStreak('Recorde: 4 dias'), findsOneWidget, reason: '$platform');
      expect(inStreak(keepText), findsNothing, reason: '$platform');
    });
  });

  testWidgets('SEQ-09 toque no cartão abre as estatísticas', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 1);
      await pumpApp(tester, db, startTab: null, now: () => today);
      await scrollLobbyTo(tester, streakCard);

      await tester.tap(streakCard);
      await tester.pumpAndSettle();

      expect(find.byType(StatsPage), findsOneWidget, reason: '$platform');
      expect(find.descendant(of: find.byType(AppBar), matching: find.text('Estatísticas')), findsOneWidget);
    });
  });
}
