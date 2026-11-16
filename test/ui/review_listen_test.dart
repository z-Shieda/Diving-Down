import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'catalog_review_test.dart' show realCatalog;

const listenNormal = Key('listen-normal');
const listenSlow = Key('listen-slow');

/// Deck [name] em [language] com um cartão; abre a revisão dele.
Future<FakeSpeaker> reviewOne(
  WidgetTester tester, {
  String name = 'Japonês N5',
  DeckLanguage language = DeckLanguage.ja,
  required String front,
  String? reading,
}) async {
  final db = openDb();
  final deck = await DeckService(db).create(name, language);
  await CardService(db).add(deck.id, front, 'verso', reading);
  final speaker = FakeSpeaker();
  await pumpApp(tester, db, speaker: speaker);
  await openReview(tester, name);
  return speaker;
}

Future<void> openReview(WidgetTester tester, String deckName) async {
  await tester.tap(find.widgetWithText(ListTile, deckName));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
  await tester.pumpAndSettle();
}

Future<void> showBack(WidgetTester tester) async {
  await tester.tap(find.text('Mostrar verso'));
  await tester.pumpAndSettle();
}

Future<void> tapListen(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('VOZ-02 revisão sem botões antes da resposta', (tester) async {
    final speaker = await reviewOne(tester, front: '水', reading: 'みず');

    expect(find.text('水'), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
    expect(speaker.calls, isEmpty);
  });

  testWidgets('VOZ-01 revisão mostra os botões com a resposta', (tester) async {
    final speaker = await reviewOne(tester, front: '水', reading: 'みず');
    await showBack(tester);

    expect(find.byKey(listenNormal), findsOneWidget);
    expect(find.byKey(listenSlow), findsOneWidget);
    await tapListen(tester, listenNormal);
    await tapListen(tester, listenSlow);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('みず', false), ('みず', true)]);
  });

  testWidgets('VOZ-05 revisão de cartão sem leitura fala a frente', (tester) async {
    final speaker = await reviewOne(tester, front: '水');
    await showBack(tester);

    await tapListen(tester, listenNormal);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('水', false)]);
  });

  testWidgets('VOZ-06 revisão do Kanji básicos fala on, kun e exemplo do 日', (tester) async {
    final db = openDb();
    final kanji = realCatalog().decks.firstWhere((d) => d.id == 'kanji-basicos');
    final hi = kanji.kanji.firstWhere((k) => k.kanji == '日');
    await CatalogService(db).add(CatalogDeck(id: kanji.id, kind: kanji.kind, kanji: [hi]), 'Kanji básicos');
    final speaker = FakeSpeaker();
    await pumpApp(tester, db, speaker: speaker);
    await openReview(tester, 'Kanji básicos');
    await showBack(tester);

    await waitFor(tester, find.byKey(listenNormal));
    await tapListen(tester, listenNormal);
    await tapListen(tester, listenSlow);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [
      ('にち、じつ。ひ、か。きょう', false),
      ('にち、じつ。ひ、か。きょう', true),
    ]);
  });

  testWidgets('VOZ-08 revisão de deck em inglês sem botões', (tester) async {
    final speaker = await reviewOne(tester, name: 'English', language: DeckLanguage.en, front: '水', reading: 'みず');
    await showBack(tester);

    expect(find.text('みず'), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
    expect(speaker.calls, isEmpty);
  });

  testWidgets('VOZ-09 revisão de cartão "dog" sem leitura sem botões', (tester) async {
    await reviewOne(tester, front: 'dog');
    await showBack(tester);

    expect(find.text('verso'), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
  });
}
