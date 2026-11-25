import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'listening_decks_test.dart' show activitiesIn, menuItems, openRound;

void main() {
  setUp(resetPrefs);

  testWidgets('FALA-01 deck japonês mostra Falar', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '先生', 'professor', 'せんせい');
    await ReviewService(db).record(card.id, Grade.good);
    await pumpApp(tester, db);

    // A fala está no menu "Atividades" do deck (AD-014).
    expect(activitiesIn('Japonês N5'), findsOneWidget);
    await tester.tap(activitiesIn('Japonês N5'));
    await tester.pumpAndSettle();
    expect(menuItems(tester), contains('Rodada de fala'));
    await tester.tap(find.byType(ModalBarrier).last);
    await tester.pumpAndSettle();

    await openRound(tester, 'Japonês N5', 'Rodada de fala');
    expect(find.byType(SpeakingPage), findsOneWidget);
  });

  testWidgets('FALA-02 deck que não é japonês sem Falar', (tester) async {
    final db = openDb();
    await DeckService(db).create('Deck EN', DeckLanguage.en);
    await DeckService(db).create('Deck PT', DeckLanguage.pt);
    await pumpApp(tester, db);

    expect(find.widgetWithText(ListTile, 'Deck EN'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Deck PT'), findsOneWidget);
    expect(activitiesIn('Deck EN'), findsNothing);
    expect(activitiesIn('Deck PT'), findsNothing);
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

    await openRound(tester, 'Japonês N5', 'Rodada de fala');

    expect(
      find.text('Revise alguns cartões com japonês deste deck antes de praticar a fala.'),
      findsOneWidget,
    );
    expect(find.byType(SpeakingPage), findsNothing);
  });
}
