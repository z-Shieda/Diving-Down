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

/// Deck [name] em [language] com os cartões (frente, leitura); abre a lista dele.
Future<FakeSpeaker> openCards(
  WidgetTester tester,
  List<(String, String?)> cards, {
  String name = 'Japonês N5',
  DeckLanguage language = DeckLanguage.ja,
}) async {
  final db = openDb();
  final deck = await DeckService(db).create(name, language);
  for (final (front, reading) in cards) {
    await CardService(db).add(deck.id, front, 'verso de $front', reading);
  }
  final speaker = FakeSpeaker();
  await pumpApp(tester, db, speaker: speaker);
  await tester.tap(find.widgetWithText(ListTile, name));
  await tester.pumpAndSettle();
  return speaker;
}

/// O botão [key] da linha cuja frente é [front].
Finder inRow(String front, Key key) =>
    find.descendant(of: find.widgetWithText(ListTile, front), matching: find.byKey(key));

Future<void> tapListen(WidgetTester tester, Finder button) async {
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('VOZ-23 lista fala o texto de cada cartão', (tester) async {
    final speaker = await openCards(tester, [('水', 'みず'), ('火', null)]);

    for (final front in ['水', '火']) {
      expect(inRow(front, listenNormal), findsOneWidget, reason: front);
      expect(inRow(front, listenSlow), findsOneWidget, reason: front);
    }
    await tapListen(tester, inRow('水', listenNormal));
    await tapListen(tester, inRow('火', listenSlow));
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('みず', false), ('火', true)]);
  });

  testWidgets('VOZ-23 lista do Kanji básicos fala leituras e exemplo do 日', (tester) async {
    final db = openDb();
    final kanji = realCatalog().decks.firstWhere((d) => d.id == 'kanji-basicos');
    final hi = kanji.kanji.firstWhere((k) => k.kanji == '日');
    await CatalogService(db).add(CatalogDeck(id: kanji.id, kind: kanji.kind, kanji: [hi]), 'Kanji básicos');
    final speaker = FakeSpeaker();
    await pumpApp(tester, db, speaker: speaker);
    await tester.tap(find.widgetWithText(ListTile, 'Kanji básicos'));
    await tester.pumpAndSettle();

    await waitFor(tester, inRow('日', listenNormal));
    await tapListen(tester, inRow('日', listenNormal));
    await tapListen(tester, inRow('日', listenSlow));
    expect(speaker.calls.map((c) => (c.text, c.slow)), [
      ('にち、じつ。ひ、か。きょう', false),
      ('にち、じつ。ひ、か。きょう', true),
    ]);
  });

  testWidgets('VOZ-09 linha "dog" da lista sem botões', (tester) async {
    await openCards(tester, [('dog', null), ('水', 'みず')]);

    expect(find.widgetWithText(ListTile, 'dog'), findsOneWidget);
    expect(inRow('dog', listenNormal), findsNothing);
    expect(inRow('dog', listenSlow), findsNothing);
    expect(inRow('水', listenNormal), findsOneWidget);
  });

  testWidgets('VOZ-24 lista de deck não japonês sem botões', (tester) async {
    final speaker = await openCards(tester, [('水', 'みず'), ('casa', null)],
        name: 'Vocabulário', language: DeckLanguage.pt);

    expect(find.widgetWithText(ListTile, '水'), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
    expect(speaker.calls, isEmpty);
  });
  testWidgets('VOZ-27 última linha da lista fica tocável', (tester) async {
    const kana = 'あいうえおかきくけこさしすせそたちつてと';
    final speaker = await openCards(tester, [for (final k in kana.split('')) (k, null)]);
    expect(find.text('と'), findsNothing, reason: 'a lista precisa rolar');

    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text('と'), findsOneWidget);

    // Sem desligar o warnIfMissed: o toque tem de cair no botão, não no "Adicionar cartão".
    await tapListen(tester, inRow('と', listenNormal));
    expect(speaker.calls.map((c) => c.text), ['と']);
  });
}
