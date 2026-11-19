import 'package:diving_down/data/database.dart' show Grade;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards, lobbyTotal, onBoth;

/// A linha de decks abaixo do total.
final todayLine = find.byKey(const ValueKey('lobby-today-line'));

/// O botão "Revisar" do Início.
final reviewButton = find.widgetWithText(FilledButton, 'Revisar');

/// O quanto a barra do dia está cheia.
double? progress(WidgetTester tester) =>
    tester.widget<LinearProgressIndicator>(find.byKey(const ValueKey('lobby-progress'))).value;

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-10 total de hoje soma os decks', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await deckWithCards(db, 'Kanji', 3);
      await deckWithCards(db, 'Vazio', 0);
      await pumpApp(tester, db, startTab: null);

      expect(lobbyTotal(tester), '5');
      expect(find.text('cartões'), findsOneWidget);

      // Os mesmos números da aba Decks.
      await openTab(tester, HomeTab.decks);
      expect(find.text('2 para hoje'), findsOneWidget);
      expect(find.text('3 para hoje'), findsOneWidget);
      expect(find.text('0 para hoje'), findsOneWidget);
    });

    // Um cartão: singular.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 1);
      await pumpApp(tester, db, startTab: null);

      expect(lobbyTotal(tester), '1');
      expect(find.text('cartão'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-15 total zero mostra Nada para revisar hoje', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Vazio', 0);
      await pumpApp(tester, db, startTab: null);

      expect(lobbyTotal(tester), '0');
      expect(find.text('Nada para revisar hoje'), findsOneWidget);
      expect(reviewButton, findsNothing);
      expect(find.text('Revisar'), findsNothing);
    });

    // Com cartões, "Revisar" e nada do aviso.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await pumpApp(tester, db, startTab: null);

      expect(reviewButton, findsOneWidget);
      expect(find.text('Nada para revisar hoje'), findsNothing);
    });
  });

  testWidgets('LOBBY-48 linha de decks abaixo do total', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await deckWithCards(db, 'Kanji', 3);
      await deckWithCards(db, 'Vazio', 0);
      await deckWithCards(db, 'Kana', 2);
      await pumpApp(tester, db, startTab: null);

      // Na ordem de Meus decks, só os que têm cartões, separados por " · ".
      expect(tester.widget<Text>(todayLine).data, 'Kanji 3 · Hiragana 2 · Kana 2');
      expect(tester.getTopLeft(todayLine).dy, greaterThan(tester.getBottomLeft(find.byKey(const ValueKey('lobby-total'))).dy));
      expect(tester.renderObject<RenderParagraph>(todayLine).didExceedMaxLines, isFalse);
    });

    // O que não cabe numa linha é cortado com "…".
    await onBoth(tester, (platform, db) async {
      for (final name in ['Vocabulário do capítulo um', 'Vocabulário do capítulo dois', 'Vocabulário do capítulo três',
        'Vocabulário do capítulo quatro', 'Vocabulário do capítulo cinco']) {
        await deckWithCards(db, name, 1);
      }
      await pumpApp(tester, db, startTab: null);

      final line = tester.widget<Text>(todayLine);
      expect(line.maxLines, 1);
      expect(line.overflow, TextOverflow.ellipsis);
      final paragraph = tester.renderObject<RenderParagraph>(todayLine);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(paragraph.size.height, lessThan(2 * paragraph.preferredLineHeight));
    });
  });

  testWidgets('LOBBY-49 barra de progresso do dia', (tester) async {
    await onBoth(tester, (platform, db) async {
      // Sem cartões e sem revisões: barra vazia.
      await deckWithCards(db, 'Vazio', 0);
      await pumpApp(tester, db, startTab: null);
      expect(progress(tester), 0);
    });

    await onBoth(tester, (platform, db) async {
      final deck = await deckWithCards(db, 'Hiragana', 4);
      final cards = await CardService(db).listByDeck(deck.id);
      // Uma revisão da agenda hoje e uma de treino livre, que não conta.
      await ReviewService(db).record(cards[0].id, Grade.good);
      await ReviewService(db).record(cards[1].id, Grade.good, practice: true);
      await pumpApp(tester, db, startTab: null);

      // 1 revisado ÷ (1 revisado + 3 para hoje).
      expect(lobbyTotal(tester), '3');
      expect(progress(tester), 0.25);
    });

    // Tudo revisado: barra cheia.
    await onBoth(tester, (platform, db) async {
      final deck = await deckWithCards(db, 'Hiragana', 2);
      for (final card in await CardService(db).listByDeck(deck.id)) {
        await ReviewService(db).record(card.id, Grade.good);
      }
      await deckWithCards(db, 'Outro', 0);
      await pumpApp(tester, db, startTab: null);

      expect(lobbyTotal(tester), '0');
      expect(progress(tester), 1);
    });
  });
}
