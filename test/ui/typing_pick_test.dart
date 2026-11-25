import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/deck_actions.dart';
import 'package:diving_down/ui/typing_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'deck_actions_test.dart' show onEachPlatform;
import 'typing_launcher_test.dart' show typeableDeck;

/// Deck [name] em [language] com duas palavras com kanji revisadas.
Future<Deck> _deck(AppDatabase db, String name, DeckLanguage language) => typeableDeck(
      db,
      name,
      [('今日', 'hoje', 'きょう', true), ('水', 'água', 'みず', true)],
      language: language,
    );

Future<Catalog> _noCatalog() => throw StateError('catálogo não esperado');

/// Uma tela com o botão "Digitar" que chama [pickJapaneseDeckAndType] com
/// todos os decks do banco.
Future<void> _pumpTypeButton(WidgetTester tester, AppDatabase db) async {
  final decks = await DeckService(db).list();
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => pickJapaneseDeckAndType(context, decks, db: db, loadCatalog: _noCatalog),
          child: const Text('Digitar'),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

TypingPage _page(WidgetTester tester) => tester.widget<TypingPage>(find.byType(TypingPage));

void main() {
  setUp(resetPrefs);

  testWidgets('T10 vários decks japoneses: escolher um abre a rodada dele', (tester) async {
    await onEachPlatform(tester, (db) async {
      await _deck(db, 'Japonês N5', DeckLanguage.ja);
      await _deck(db, 'Deck EN', DeckLanguage.en);
      await _deck(db, 'Kanji', DeckLanguage.ja);
      await _pumpTypeButton(tester, db);

      await tester.tap(find.text('Digitar'));
      await tester.pumpAndSettle();

      expect(find.byType(TypingPage), findsNothing);
      final dialog = find.byType(SimpleDialog);
      expect(find.descendant(of: dialog, matching: find.text('Escolha o deck')), findsOneWidget);
      final options = tester.widgetList<SimpleDialogOption>(find.byType(SimpleDialogOption));
      expect([for (final o in options) (o.child as Text).data], ['Japonês N5', 'Kanji']);

      await tester.tap(find.widgetWithText(SimpleDialogOption, 'Kanji'));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
      expect(_page(tester).deck.name, 'Kanji');
      expect(find.text('Palavra 1 de 2'), findsOneWidget);
    });
  });

  testWidgets('T10 um só deck japonês abre direto', (tester) async {
    await onEachPlatform(tester, (db) async {
      await _deck(db, 'Deck EN', DeckLanguage.en);
      await _deck(db, 'Japonês N5', DeckLanguage.ja);
      await _pumpTypeButton(tester, db);

      await tester.tap(find.text('Digitar'));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
      expect(_page(tester).deck.name, 'Japonês N5');
      expect(find.text('Palavra 1 de 2'), findsOneWidget);
    });
  });

  testWidgets('DIG-22 sem deck japonês o atalho avisa', (tester) async {
    await onEachPlatform(tester, (db) async {
      await _deck(db, 'Deck EN', DeckLanguage.en);
      await _deck(db, 'Deck PT', DeckLanguage.pt);
      await _pumpTypeButton(tester, db);

      await tester.tap(find.text('Digitar'));
      await tester.pumpAndSettle();

      expect(find.text('Crie ou importe um deck em japonês para usar a rodada de digitar.'), findsOneWidget);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(TypingPage), findsNothing);
    });
  });
}
