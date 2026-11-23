import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// O botão [tooltip] na linha do deck [name].
Finder buttonIn(String name, String tooltip) => find.descendant(
      of: find.widgetWithText(ListTile, name),
      matching: find.byTooltip(tooltip),
    );

void main() {
  setUp(resetPrefs);

  testWidgets('OUVIR-18 deck japonês mostra Rodada de ouvir', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    for (final (front, back, reading) in [('先生', 'professor', 'せんせい'), ('水', 'água', 'みず')]) {
      final card = await CardService(db).add(deck.id, front, back, reading);
      await ReviewService(db).record(card.id, Grade.good);
    }
    await DeckService(db).create('Deck EN', DeckLanguage.en);
    await DeckService(db).create('Deck PT', DeckLanguage.pt);
    await pumpApp(tester, db);

    // No deck japonês, ao lado de "Falar": mesma linha, logo à direita.
    final listen = buttonIn('Japonês N5', 'Rodada de ouvir');
    final speak = buttonIn('Japonês N5', 'Falar');
    expect(listen, findsOneWidget);
    expect(speak, findsOneWidget);
    expect(tester.getCenter(listen).dy, tester.getCenter(speak).dy);
    expect(tester.getCenter(listen).dx, greaterThan(tester.getCenter(speak).dx));
    final buttons = tester.widgetList<IconButton>(
        find.descendant(of: find.widgetWithText(ListTile, 'Japonês N5'), matching: find.byType(IconButton)));
    // O fone vem logo depois do microfone, antes do menu do deck.
    expect([for (final b in buttons) b.tooltip], ['Falar', 'Rodada de ouvir', 'Mostrar menu']);
    expect((buttons.elementAt(1).icon as Icon).icon, Icons.headphones);

    // Decks de outra língua não têm o botão.
    expect(buttonIn('Deck EN', 'Rodada de ouvir'), findsNothing);
    expect(buttonIn('Deck PT', 'Rodada de ouvir'), findsNothing);
    expect(find.byTooltip('Rodada de ouvir'), findsOneWidget);

    // Tocar abre a rodada do deck.
    await tester.tap(listen);
    await tester.pumpAndSettle();
    expect(find.byType(ListeningPage), findsOneWidget);
    expect(tester.widget<ListeningPage>(find.byType(ListeningPage)).deck.name, 'Japonês N5');
    expect(find.text('Palavra 1 de 2'), findsOneWidget);
  });
}
