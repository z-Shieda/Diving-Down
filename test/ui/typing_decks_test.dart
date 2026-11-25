import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/typing_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'listening_decks_test.dart' show activitiesIn, menuItems, openRound;
import 'typing_launcher_test.dart' show typeableDeck;

void main() {
  setUp(resetPrefs);

  testWidgets('DIG-19 menu Atividades com as três rodadas', (tester) async {
    final db = openDb();
    // Palavras com kanji revisadas, de significados diferentes: valem para as três rodadas.
    await typeableDeck(db, 'Japonês N5', [('今日', 'hoje', 'きょう', true), ('水', 'água', 'みず', true)]);
    await DeckService(db).create('Deck EN', DeckLanguage.en);
    await DeckService(db).create('Deck PT', DeckLanguage.pt);
    await pumpApp(tester, db);

    // Um só botão "Atividades" no deck japonês; os botões separados saíram.
    expect(activitiesIn('Japonês N5'), findsOneWidget);
    expect(find.byTooltip('Falar'), findsNothing);
    expect(find.byTooltip('Rodada de ouvir'), findsNothing);
    final icon = find.descendant(of: activitiesIn('Japonês N5'), matching: find.byType(Icon));
    expect(tester.widget<Icon>(icon).icon, Icons.play_circle_outline);

    // Decks de outra língua não têm o botão.
    expect(activitiesIn('Deck EN'), findsNothing);
    expect(activitiesIn('Deck PT'), findsNothing);
    expect(find.byTooltip('Atividades'), findsOneWidget);

    // O menu tem as três rodadas, nesta ordem.
    await tester.tap(activitiesIn('Japonês N5'));
    await tester.pumpAndSettle();
    expect(menuItems(tester), ['Rodada de fala', 'Rodada de ouvir', 'Rodada de digitar']);
    await tester.tap(find.byType(ModalBarrier).last);
    await tester.pumpAndSettle();

    // Cada item abre a sua rodada do deck.
    await openRound(tester, 'Japonês N5', 'Rodada de fala');
    expect(tester.widget<SpeakingPage>(find.byType(SpeakingPage)).deck.name, 'Japonês N5');
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();

    await openRound(tester, 'Japonês N5', 'Rodada de ouvir');
    expect(tester.widget<ListeningPage>(find.byType(ListeningPage)).deck.name, 'Japonês N5');
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();

    await openRound(tester, 'Japonês N5', 'Rodada de digitar');
    expect(tester.widget<TypingPage>(find.byType(TypingPage)).deck.name, 'Japonês N5');
    expect(find.text('Palavra 1 de 2'), findsOneWidget);
  });
}
