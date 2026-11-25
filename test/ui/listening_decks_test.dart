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

/// O botão "Atividades" na linha do deck [name] (AD-014).
Finder activitiesIn(String name) => buttonIn(name, 'Atividades');

/// Os textos do menu aberto, na ordem.
List<String?> menuItems(WidgetTester tester) => [
      for (final item in tester.widgetList<PopupMenuItem<Object?>>(
          find.byWidgetPredicate((w) => w is PopupMenuItem)))
        (item.child as Text).data,
    ];

/// Abre a rodada [round] pelo menu "Atividades" do deck [name] (AD-014).
Future<void> openRound(WidgetTester tester, String name, String round) async {
  await tester.tap(activitiesIn(name));
  await tester.pumpAndSettle();
  await tester.tap(find.text(round).last);
  await tester.pumpAndSettle();
}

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

    // No deck japonês, "Rodada de ouvir" está no menu "Atividades", logo depois
    // de "Rodada de fala" (AD-014).
    expect(activitiesIn('Japonês N5'), findsOneWidget);
    await tester.tap(activitiesIn('Japonês N5'));
    await tester.pumpAndSettle();
    final items = menuItems(tester);
    expect(items, contains('Rodada de fala'));
    expect(items.indexOf('Rodada de ouvir'), items.indexOf('Rodada de fala') + 1);
    await tester.tap(find.byType(ModalBarrier).last);
    await tester.pumpAndSettle();

    // Decks de outra língua não têm o menu.
    expect(activitiesIn('Deck EN'), findsNothing);
    expect(activitiesIn('Deck PT'), findsNothing);
    expect(find.byTooltip('Atividades'), findsOneWidget);

    // Tocar abre a rodada do deck.
    await openRound(tester, 'Japonês N5', 'Rodada de ouvir');
    expect(find.byType(ListeningPage), findsOneWidget);
    expect(tester.widget<ListeningPage>(find.byType(ListeningPage)).deck.name, 'Japonês N5');
    expect(find.text('Palavra 1 de 2'), findsOneWidget);
  });
}
