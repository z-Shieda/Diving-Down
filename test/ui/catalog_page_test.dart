import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/ui/catalog_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'theme_test.dart' show expectDarkBackground;

/// O asset real, lido direto do disco para conferir a tela.
Map<String, Object?> catalogAsset() =>
    jsonDecode(File('assets/catalog/catalog_ja_v1.json').readAsStringSync()) as Map<String, Object?>;

/// Espera fora do relógio falso até [finder] aparecer (asset e banco de verdade).
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(finder, findsWidgets);
}

/// Abre o app e, por cima da lista de decks, a tela do catálogo com o asset real.
Future<void> openCatalogPage(WidgetTester tester, AppDatabase db) async {
  await pumpApp(tester, db);
  Navigator.of(tester.element(find.byType(DecksPage))).push(
    MaterialPageRoute<void>(builder: (_) => CatalogPage(db: db)),
  );
  await tester.pump();
  await waitFor(tester, find.text('Kanji básicos'));
}

/// O item do catálogo com o título [name].
Finder catalogTile(String name) => find.ancestor(of: find.text(name), matching: find.byType(ListTile));

Finder inTile(String name, Finder matching) => find.descendant(of: catalogTile(name), matching: matching);

/// O botão "Adicionar" do item [name].
Finder addButton(String name) =>
    find.descendant(of: catalogTile(name), matching: find.widgetWithText(FilledButton, 'Adicionar'));

/// Toca em "Adicionar" no item [name] e espera o aviso [message].
Future<void> addFromCatalog(WidgetTester tester, String name, String message) async {
  await tester.tap(addButton(name));
  await tester.pump();
  await waitFor(tester, find.text(message));
}

void main() {
  setUp(resetPrefs);

  testWidgets('CAT-01 catálogo mostra os três decks com cartões e descrição', (tester) async {
    await openCatalogPage(tester, openDb());

    expect(find.text('Conteúdo pronto'), findsOneWidget);
    const names = ['Hiragana', 'Katakana', 'Kanji básicos'];
    final tops = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
    expect(tops[0], lessThan(tops[1]));
    expect(tops[1], lessThan(tops[2]));
    expect(inTile('Hiragana', find.text('104 cartões')), findsOneWidget);
    expect(inTile('Katakana', find.text('104 cartões')), findsOneWidget);
    expect(inTile('Kanji básicos', find.text('100 cartões')), findsOneWidget);
    expect(inTile('Hiragana', find.text('Aprenda a ler os 104 sons do hiragana.')), findsOneWidget);
    expect(inTile('Katakana', find.text('Aprenda a ler os 104 sons do katakana.')), findsOneWidget);
    expect(inTile('Kanji básicos', find.text('Os 100 kanji mais usados, com significado, leituras e exemplo.')),
        findsOneWidget);
    for (final n in names) {
      expect(addButton(n), findsOneWidget, reason: n);
    }
  });

  testWidgets('CAT-02 adicionar cria o deck com os cartões em ordem e avisa', (tester) async {
    final db = openDb();
    await openCatalogPage(tester, db);

    await addFromCatalog(tester, 'Kanji básicos', 'Deck adicionado: Kanji básicos');

    final items = ((catalogAsset()['decks'] as List)[2] as Map<String, Object?>)['itens'] as List;
    final (decks, cards) = (await tester.runAsync(() async {
      final decks = await DeckService(db).list();
      return (decks, await CardService(db).listByDeck(decks.single.id));
    }))!;
    expect(decks.map((d) => d.name), ['Kanji básicos']);
    expect(cards, hasLength(100));
    expect(cards[0].front, (items[0] as Map)['kanji']);
    expect(cards[1].front, (items[1] as Map)['kanji']);
    expect(cards[0].back.split('\n').first, (items[0] as Map)['significado']);
    expect(cards[1].back.split('\n').first, (items[1] as Map)['significado']);
    expect([for (final c in cards) c.front], [for (final i in items) (i as Map)['kanji']]);
  });

  testWidgets('CAT-03 item adicionado mostra Já adicionado sem botão', (tester) async {
    final db = openDb();
    await openCatalogPage(tester, db);

    await addFromCatalog(tester, 'Kanji básicos', 'Deck adicionado: Kanji básicos');

    expect(inTile('Kanji básicos', find.text('Já adicionado')), findsOneWidget);
    expect(inTile('Kanji básicos', find.byType(FilledButton)), findsNothing);
    expect(inTile('Kanji básicos', find.text('Adicionar')), findsNothing);
    for (final other in ['Hiragana', 'Katakana']) {
      expect(addButton(other), findsOneWidget, reason: other);
      expect(tester.widget<FilledButton>(addButton(other)).onPressed, isNotNull, reason: other);
      expect(inTile(other, find.text('Já adicionado')), findsNothing, reason: other);
    }

    // Tocar em "Já adicionado" não adiciona de novo.
    await tester.tap(inTile('Kanji básicos', find.text('Já adicionado')));
    await tester.pumpAndSettle();
    final decks = (await tester.runAsync(() => DeckService(db).list()))!;
    expect(decks, hasLength(1));

    // Fechar e abrir de novo: continua "Já adicionado".
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(DecksPage))).push(
      MaterialPageRoute<void>(builder: (_) => CatalogPage(db: db)),
    );
    await tester.pump();
    await waitFor(tester, find.text('Kanji básicos'));
    expect(inTile('Kanji básicos', find.text('Já adicionado')), findsOneWidget);
    expect(inTile('Kanji básicos', find.byType(FilledButton)), findsNothing);
  });

  testWidgets('CAT-06 nome repetido vira cópia', (tester) async {
    final db = openDb();
    await tester.runAsync(() => DeckService(db).create('Hiragana', DeckLanguage.ja));
    await openCatalogPage(tester, db);

    await addFromCatalog(tester, 'Hiragana', 'Deck adicionado: Hiragana (cópia)');

    final names = (await tester.runAsync(() => DeckService(db).list()))!.map((d) => d.name).toSet();
    expect(names, {'Hiragana', 'Hiragana (cópia)'});
    expect(inTile('Hiragana', find.text('Já adicionado')), findsOneWidget);
  });

  testWidgets('CAT-07 falha ao adicionar avisa e Adicionar volta', (tester) async {
    final db = openDb();
    await tester.runAsync(() => db.customStatement('''
      CREATE TRIGGER falha_no_meio BEFORE INSERT ON cards
      WHEN (SELECT COUNT(*) FROM cards) >= 2
      BEGIN SELECT RAISE(ABORT, 'falha no meio'); END
    '''));
    await openCatalogPage(tester, db);

    await addFromCatalog(tester, 'Hiragana', 'Não foi possível adicionar o deck.');

    expect(addButton('Hiragana'), findsOneWidget);
    expect(tester.widget<FilledButton>(addButton('Hiragana')).onPressed, isNotNull);
    expect(inTile('Hiragana', find.text('Já adicionado')), findsNothing);
    final (decks, cards) = (await tester.runAsync(
      () async => (await db.select(db.decks).get(), await db.select(db.cards).get()),
    ))!;
    expect(decks, isEmpty);
    expect(cards, isEmpty);
  });

  testWidgets('CAT-01 catálogo cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openCatalogPage(tester, openDb());

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('Conteúdo pronto'))).brightness, Brightness.dark);
    expectDarkBackground(tester, find.text('Kanji básicos'), 'lista do catálogo');
    for (final n in ['Hiragana', 'Katakana', 'Kanji básicos']) {
      expect(tester.getRect(addButton(n)).right, lessThanOrEqualTo(360), reason: n);
    }
    expect(
      tester.getRect(find.text('Os 100 kanji mais usados, com significado, leituras e exemplo.')).right,
      lessThanOrEqualTo(360),
    );

    await addFromCatalog(tester, 'Kanji básicos', 'Deck adicionado: Kanji básicos');
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Já adicionado')).right, lessThanOrEqualTo(360));
    expectDarkBackground(tester, find.text('Deck adicionado: Kanji básicos'), 'aviso do catálogo');
  });
}
