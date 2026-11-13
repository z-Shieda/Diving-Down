import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/ui/catalog_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/kana_page.dart';
import 'package:diving_down/ui/review_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'kana_page_test.dart' show chooseSource, openKanaPage, pushKanaPage;

Finder get addDeckButton => find.widgetWithText(FilledButton, 'Adicionar deck');
Finder get reviewDeckButton => find.text('Revisar deck');

/// Adiciona o deck [id] do catálogo, como em "Conteúdo pronto".
Future<Deck> addCatalogDeck(WidgetTester tester, AppDatabase db, String id, String name) async =>
    (await tester.runAsync(() async {
      final catalog = await loadBundledCatalog();
      return CatalogService(db).add(catalog.decks.singleWhere((d) => d.id == id), name);
    }))!;

Future<List<Deck>> decksIn(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.decks).get()))!;

void main() {
  setUp(resetPrefs);

  testWidgets('DECK-01 aviso de deck não adicionado', (tester) async {
    await openKanaPage(tester, openDb());

    expect(find.text('O deck Hiragana ainda não foi adicionado'), findsOneWidget);
    expect(addDeckButton, findsOneWidget);
    expect(reviewDeckButton, findsNothing);

    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
    await tester.pumpAndSettle();
    expect(find.text('O deck Katakana ainda não foi adicionado'), findsOneWidget);
    expect(addDeckButton, findsOneWidget);
  });

  testWidgets('DECK-02 adicionar deck pela tela de kana', (tester) async {
    final db = openDb();
    await openKanaPage(tester, db);
    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
    await tester.pumpAndSettle();

    await tester.tap(addDeckButton);
    await tester.pump();
    await waitFor(tester, reviewDeckButton);

    expect(find.text('O deck Katakana ainda não foi adicionado'), findsNothing);
    expect(addDeckButton, findsNothing);
    final decks = await decksIn(tester, db);
    expect(decks.single.catalogId, 'katakana');
    expect(decks.single.name, 'Katakana');
    final cards = (await tester.runAsync(() => db.select(db.cards).get()))!;
    expect(cards, hasLength(104));
    expect(cards.first.front, 'ア');

    // O deck aparece na lista de decks.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, db);
    expect(find.descendant(of: find.byType(DecksPage), matching: find.text('Katakana')), findsOneWidget);
  });

  testWidgets('DECK-03 revisar deck abre a revisão', (tester) async {
    final db = openDb();
    await addCatalogDeck(tester, db, 'hiragana', 'Hiragana');
    await openKanaPage(tester, db);
    expect(find.text('O deck Hiragana ainda não foi adicionado'), findsNothing);

    await tester.tap(reviewDeckButton);
    await tester.pumpAndSettle();

    expect(find.byType(ReviewPage), findsOneWidget);
    expect(find.text('Mostrar verso'), findsOneWidget);
    // A fila de hoje: um dos 20 cartões novos do dia do deck (limite padrão do catálogo).
    final cards = (await tester.runAsync(() => db.select(db.cards).get()))!;
    final shown = [
      for (final c in cards.take(20))
        if (find.descendant(of: find.byType(ReviewPage), matching: find.text(c.front)).evaluate().isNotEmpty) c.front,
    ];
    expect(shown, hasLength(1));
  });

  testWidgets('DECK-04 falha ao adicionar mantém o aviso', (tester) async {
    final db = openDb();
    await tester.runAsync(() => db.customStatement('''
      CREATE TRIGGER falha_no_meio BEFORE INSERT ON cards
      WHEN (SELECT COUNT(*) FROM cards) >= 2
      BEGIN SELECT RAISE(ABORT, 'falha no meio'); END
    '''));
    await openKanaPage(tester, db);

    await tester.tap(addDeckButton);
    await tester.pump();
    await waitFor(tester, find.text('Não foi possível adicionar o deck.'));

    expect(find.text('O deck Hiragana ainda não foi adicionado'), findsOneWidget);
    expect(tester.widget<FilledButton>(addDeckButton).onPressed, isNotNull);
    expect(reviewDeckButton, findsNothing);
    expect(await decksIn(tester, db), isEmpty);
  });

  testWidgets('STATE-10 deck apagado volta o aviso', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = openDb();
    final deck = await addCatalogDeck(tester, db, 'hiragana', 'Hiragana');
    await tester.runAsync(() async {
      final card = await (db.select(db.cards)..where((c) => c.front.equals('あ'))).getSingle();
      await db.into(db.reviews).insert(
          ReviewsCompanion.insert(cardId: card.id, grade: Grade.good, reviewedAt: DateTime(2026, 11, 1, 10)));
    });
    await openKanaPage(tester, db);
    await chooseSource(tester, 'Revisão');
    expect(reviewDeckButton, findsOneWidget);
    expect(find.bySemanticsLabel('あ, a, Aprendendo'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.runAsync(() => DeckService(db).delete(deck.id));
    await pushKanaPage(tester, db);
    await chooseSource(tester, 'Revisão');

    expect(find.byType(KanaPage), findsOneWidget);
    expect(find.text('O deck Hiragana ainda não foi adicionado'), findsOneWidget);
    expect(addDeckButton, findsOneWidget);
    expect(find.bySemanticsLabel('あ, a, Novo'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r', (Aprendendo|Aprendido)$')), findsNothing);
    semantics.dispose();
  });
}
