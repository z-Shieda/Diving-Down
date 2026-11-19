import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/catalog_page.dart';
import 'package:diving_down/ui/deck_actions.dart';
import 'package:diving_down/ui/hearer_scope.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_hearer.dart';
import '../support/fake_speaker.dart';
import 'app_harness.dart';

const platforms = [TargetPlatform.android, TargetPlatform.windows];

/// Deck [name] em [language] com um cartão japonês já revisado (elegível para a fala).
Future<void> speakableDeck(AppDatabase db, String name, DeckLanguage language) async {
  final deck = await DeckService(db).create(name, language);
  final card = await CardService(db).add(deck.id, '先生', 'professor', 'せんせい');
  await ReviewService(db).record(card.id, Grade.good);
}

/// Uma tela com o botão "Rodada de fala" que chama [pickJapaneseDeckAndSpeak]
/// com todos os decks do banco.
Future<void> pumpSpeakButton(WidgetTester tester, AppDatabase db) async {
  final reading = ReadingSettings(await SharedPreferences.getInstance());
  final decks = await DeckService(db).list();
  await tester.pumpWidget(SpeechScope(
    speaker: FakeSpeaker(),
    child: HearerScope(
      hearer: FakeHearer(),
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => pickJapaneseDeckAndSpeak(context, decks,
                  db: db, reading: reading, loadCatalog: loadBundledCatalog),
              child: const Text('Rodada de fala'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

/// Roda [body] no Android e no Windows, cada um com banco e tela novos.
Future<void> onEachPlatform(WidgetTester tester, Future<void> Function(AppDatabase db) body) async {
  for (final platform in platforms) {
    final db = AppDatabase(NativeDatabase.memory());
    debugDefaultTargetPlatformOverride = platform;
    try {
      await body(db);
    } finally {
      debugDefaultTargetPlatformOverride = null;
      await tester.pumpWidget(const SizedBox());
      await db.close();
    }
  }
}

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-23 um deck japonês abre a rodada direto', (tester) async {
    await onEachPlatform(tester, (db) async {
      await speakableDeck(db, 'Deck EN', DeckLanguage.en);
      await speakableDeck(db, 'Japonês N5', DeckLanguage.ja);
      await pumpSpeakButton(tester, db);

      await tester.tap(find.text('Rodada de fala'));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(SpeakingPage), findsOneWidget);
      expect(tester.widget<SpeakingPage>(find.byType(SpeakingPage)).deck.name, 'Japonês N5');
    });
  });

  testWidgets('LOBBY-24 vários decks japoneses pedem a escolha', (tester) async {
    await onEachPlatform(tester, (db) async {
      await speakableDeck(db, 'Japonês N5', DeckLanguage.ja);
      await speakableDeck(db, 'Deck EN', DeckLanguage.en);
      await speakableDeck(db, 'Kanji', DeckLanguage.ja);
      await pumpSpeakButton(tester, db);

      await tester.tap(find.text('Rodada de fala'));
      await tester.pumpAndSettle();

      expect(find.byType(SpeakingPage), findsNothing);
      final dialog = find.byType(SimpleDialog);
      expect(dialog, findsOneWidget);
      expect(find.descendant(of: dialog, matching: find.text('Escolha o deck')), findsOneWidget);
      final options = tester.widgetList<SimpleDialogOption>(find.byType(SimpleDialogOption));
      expect([for (final o in options) (o.child as Text).data], ['Japonês N5', 'Kanji']);

      await tester.tap(find.widgetWithText(SimpleDialogOption, 'Kanji'));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(SpeakingPage), findsOneWidget);
      expect(tester.widget<SpeakingPage>(find.byType(SpeakingPage)).deck.name, 'Kanji');
    });
  });

  testWidgets('LOBBY-25 sem deck japonês avisa e não abre a rodada', (tester) async {
    await onEachPlatform(tester, (db) async {
      await speakableDeck(db, 'Deck EN', DeckLanguage.en);
      await speakableDeck(db, 'Deck PT', DeckLanguage.pt);
      await pumpSpeakButton(tester, db);

      await tester.tap(find.text('Rodada de fala'));
      await tester.pumpAndSettle();

      expect(find.text('Crie ou importe um deck em japonês para usar a rodada de fala.'), findsOneWidget);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(SpeakingPage), findsNothing);
    });
  });
}
