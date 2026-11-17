import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// O botão "Falar" na linha do deck [name].
Finder speakIn(String name) => find.descendant(
      of: find.widgetWithText(ListTile, name),
      matching: find.byTooltip('Falar'),
    );

void main() {
  setUp(resetPrefs);

  testWidgets('FALA-01 deck japonês mostra Falar', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '先生', 'professor', 'せんせい');
    await ReviewService(db).record(card.id, Grade.good);
    await pumpApp(tester, db);

    expect(speakIn('Japonês N5'), findsOneWidget);

    await tester.tap(speakIn('Japonês N5'));
    await tester.pumpAndSettle();
    expect(find.byType(SpeakingPage), findsOneWidget);
  });

  testWidgets('FALA-02 deck que não é japonês sem Falar', (tester) async {
    final db = openDb();
    await DeckService(db).create('Deck EN', DeckLanguage.en);
    await DeckService(db).create('Deck PT', DeckLanguage.pt);
    await pumpApp(tester, db);

    expect(find.widgetWithText(ListTile, 'Deck EN'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Deck PT'), findsOneWidget);
    expect(speakIn('Deck EN'), findsNothing);
    expect(speakIn('Deck PT'), findsNothing);
    expect(find.byTooltip('Falar'), findsNothing);
  });

  testWidgets('FALA-05 sem cartão elegível mostra a mensagem', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final cards = CardService(db);
    // Com japonês mas nunca revisado; revisado mas só com romaji.
    await cards.add(deck.id, '先生', 'professor', 'せんせい');
    final romaji = await cards.add(deck.id, 'sensei', 'professor', null);
    await ReviewService(db).record(romaji.id, Grade.good);
    await pumpApp(tester, db);

    await tester.tap(speakIn('Japonês N5'));
    await tester.pumpAndSettle();

    expect(
      find.text('Revise alguns cartões com japonês deste deck antes de praticar a fala.'),
      findsOneWidget,
    );
    expect(find.byType(SpeakingPage), findsNothing);
  });
}
