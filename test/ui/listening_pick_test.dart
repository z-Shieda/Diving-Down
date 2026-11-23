import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/deck_actions.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'deck_actions_test.dart' show onEachPlatform;

/// Deck [name] em [language] com dois cartões japoneses revisados, de versos
/// diferentes (elegível para a rodada de ouvir).
Future<void> listenableDeck(AppDatabase db, String name, DeckLanguage language) async {
  final deck = await DeckService(db).create(name, language);
  for (final (front, back, reading) in [('先生', 'professor', 'せんせい'), ('水', 'água', 'みず')]) {
    final card = await CardService(db).add(deck.id, front, back, reading);
    await ReviewService(db).record(card.id, Grade.good);
  }
}

/// Uma tela com o botão "Ouvir" que chama [pickJapaneseDeckAndListen] com
/// todos os decks do banco.
Future<FakeSpeaker> pumpListenButton(WidgetTester tester, AppDatabase db) async {
  final decks = await DeckService(db).list();
  final speaker = FakeSpeaker();
  await tester.pumpWidget(SpeechScope(
    speaker: speaker,
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => pickJapaneseDeckAndListen(context, decks, db: db),
            child: const Text('Ouvir'),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return speaker;
}

ListeningPage page(WidgetTester tester) => tester.widget<ListeningPage>(find.byType(ListeningPage));

void main() {
  setUp(resetPrefs);

  testWidgets('OUVIR-20 vários decks japoneses pedem a escolha da rodada de ouvir', (tester) async {
    await onEachPlatform(tester, (db) async {
      await listenableDeck(db, 'Japonês N5', DeckLanguage.ja);
      await listenableDeck(db, 'Deck EN', DeckLanguage.en);
      await listenableDeck(db, 'Kanji', DeckLanguage.ja);
      await pumpListenButton(tester, db);

      await tester.tap(find.text('Ouvir'));
      await tester.pumpAndSettle();

      expect(find.byType(ListeningPage), findsNothing);
      final dialog = find.byType(SimpleDialog);
      expect(dialog, findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.text('Escolha o deck')), findsOneWidget);
      final options = tester.widgetList<SimpleDialogOption>(find.byType(SimpleDialogOption));
      expect([for (final o in options) (o.child as Text).data], ['Japonês N5', 'Kanji']);

      await tester.tap(find.widgetWithText(SimpleDialogOption, 'Kanji'));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(ListeningPage), findsOneWidget);
      expect(page(tester).deck.name, 'Kanji');
      expect(find.text('Palavra 1 de 2'), findsOneWidget);
    });
  });

  testWidgets('OUVIR-20 um deck japonês abre a rodada de ouvir direto', (tester) async {
    await onEachPlatform(tester, (db) async {
      await listenableDeck(db, 'Deck EN', DeckLanguage.en);
      await listenableDeck(db, 'Japonês N5', DeckLanguage.ja);
      final speaker = await pumpListenButton(tester, db);

      await tester.tap(find.text('Ouvir'));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(ListeningPage), findsOneWidget);
      expect(page(tester).deck.name, 'Japonês N5');
      expect(speaker.calls, hasLength(1));
    });
  });

  testWidgets('OUVIR-20 sem deck japonês avisa e não abre a rodada de ouvir', (tester) async {
    await onEachPlatform(tester, (db) async {
      await listenableDeck(db, 'Deck EN', DeckLanguage.en);
      await listenableDeck(db, 'Deck PT', DeckLanguage.pt);
      final speaker = await pumpListenButton(tester, db);

      await tester.tap(find.text('Ouvir'));
      await tester.pumpAndSettle();

      expect(find.text('Crie ou importe um deck em japonês para usar a rodada de ouvir.'), findsOneWidget);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(ListeningPage), findsNothing);
      expect(speaker.calls, isEmpty);
    });
  });
}
