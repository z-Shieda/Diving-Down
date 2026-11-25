import 'dart:math';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/deck_actions.dart';
import 'package:diving_down/ui/typing_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Doze palavras com kanji e leitura em kana.
const _words = [
  ('今日', 'hoje', 'きょう'),
  ('日本', 'Japão', 'にほん'),
  ('先生', 'professor', 'せんせい'),
  ('水', 'água', 'みず'),
  ('火', 'fogo', 'ひ'),
  ('木', 'árvore', 'き'),
  ('山', 'montanha', 'やま'),
  ('川', 'rio', 'かわ'),
  ('花', 'flor', 'はな'),
  ('雨', 'chuva', 'あめ'),
  ('空', 'céu', 'そら'),
  ('海', 'mar', 'うみ'),
];

/// Deck `ja` com os cartões (frente, verso, leitura, revisado).
Future<Deck> typeableDeck(AppDatabase db, String name, List<(String, String, String?, bool)> cards,
    {DeckLanguage language = DeckLanguage.ja}) async {
  final deck = await DeckService(db).create(name, language);
  for (final (front, back, reading, reviewed) in cards) {
    final card = await CardService(db).add(deck.id, front, back, reading);
    if (reviewed) await ReviewService(db).record(card.id, Grade.good);
  }
  return deck;
}

/// O deck do catálogo não entra nestes testes: ler o catálogo é erro.
Future<Catalog> _noCatalog() => throw StateError('catálogo não esperado');

/// Uma tela com o botão "Rodada de digitar" que chama [startTyping] no [deck].
Future<void> _pumpButton(WidgetTester tester, AppDatabase db, Deck deck) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => startTyping(context, deck, db: db, loadCatalog: _noCatalog, random: Random(7)),
          child: const Text('Rodada de digitar'),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Rodada de digitar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('DIG-01 rodada de digitar com até 10 cartões sem repetir', (tester) async {
    final db = openDb();
    final deck = await typeableDeck(db, 'Japonês N5', [
      for (final (front, back, reading) in _words) (front, back, reading, true),
      // Fora: nunca revisado; só kana.
      ('学校', 'escola', 'がっこう', false),
      ('すし', 'sushi', 'すし', true),
    ]);
    await _pumpButton(tester, db, deck);

    expect(find.byType(TypingPage), findsOneWidget);
    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    final round = tester.widget<TypingPage>(find.byType(TypingPage)).round;
    final fronts = [for (final c in round.cards) c.front];
    expect(fronts, hasLength(10));
    expect(fronts.toSet(), hasLength(10));
    expect(fronts.toSet().difference({for (final w in _words) w.$1}), isEmpty);
    expect(find.text(fronts.first), findsOneWidget);
  });

  testWidgets('DIG-20 deck sem elegíveis avisa', (tester) async {
    final db = openDb();
    final deck = await typeableDeck(db, 'Japonês N5', [
      ('今日', 'hoje', 'きょう', false),
      ('すし', 'sushi', 'すし', true),
      ('先生', 'professor', 'sensei', true),
    ]);
    await _pumpButton(tester, db, deck);

    expect(find.text('Este deck não tem palavras com kanji já revisadas para digitar.'), findsOneWidget);
    expect(find.byType(TypingPage), findsNothing);
    expect(find.text('Rodada de digitar'), findsOneWidget);
  });
}
