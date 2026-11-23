import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'listening_decks_test.dart' show buttonIn;

const _words = [
  ('先生', 'professor', 'せんせい'),
  ('水', 'água', 'みず'),
  ('火', 'fogo', 'ひ'),
  ('木', 'árvore', 'き'),
  ('山', 'montanha', 'やま'),
  ('川', 'rio', 'かわ'),
  ('花', 'flor', 'はな'),
  ('空', 'céu', 'そら'),
  ('雨', 'chuva', 'あめ'),
  ('猫', 'gato', 'ねこ'),
  ('犬', 'cachorro', 'いぬ'),
  ('魚', 'peixe', 'さかな'),
  ('鳥', 'pássaro', 'とり'),
];

const _others = [
  ('月', 'lua', 'つき'),
  ('日', 'sol', 'ひ'),
  ('石', 'pedra', 'いし'),
  ('海', 'mar', 'うみ'),
  ('森', 'floresta', 'もり'),
];

/// Deck `ja` [name] com [words], cada cartão revisado em [reviewedAt] (por
/// índice); devolve os ids na ordem das palavras.
Future<List<int>> _deck(AppDatabase db, String name, List<(String, String, String)> words,
    DateTime Function(int i) reviewedAt) async {
  final deck = await DeckService(db).create(name, DeckLanguage.ja);
  final ids = <int>[];
  for (final (i, (front, back, reading)) in words.indexed) {
    final card = await CardService(db).add(deck.id, front, back, reading);
    await ReviewService(db, now: () => reviewedAt(i)).record(card.id, Grade.good);
    ids.add(card.id);
  }
  return ids;
}

ListeningPage _page(WidgetTester tester) => tester.widget<ListeningPage>(find.byType(ListeningPage));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Percorre [count] palavras da rodada aberta, respondendo certo a cada uma,
/// e devolve os cartões na ordem em que apareceram.
Future<List<Card>> _walk(WidgetTester tester, int count) async {
  final seen = <Card>[];
  for (var i = 0; i < count; i++) {
    expect(find.text('Palavra ${i + 1} de ${_page(tester).round.total}'), findsOneWidget);
    final card = _page(tester).round.current;
    seen.add(card);
    await _tap(tester, find.descendant(of: find.byType(ListeningPage), matching: find.text(card.back)));
    await _tap(tester, find.byKey(const Key('listen-continue')));
  }
  return seen;
}

void main() {
  setUp(resetPrefs);

  DateTime today() => DateTime(2026, 11, 23, 10);

  testWidgets('OUVIR-01 rodada com até 10 cartões sem repetir', (tester) async {
    final db = openDb();
    // 13 elegíveis revisados hoje (fora da data) e outro deck japonês ao lado.
    final n5 = await _deck(db, 'Japonês N5', _words, (_) => DateTime(2026, 11, 23, 9));
    final other = await _deck(db, 'Kanji', _others, (_) => DateTime(2026, 10, 24, 10));
    await pumpApp(tester, db, now: today, random: Random(7));

    await tester.tap(buttonIn('Japonês N5', 'Rodada de ouvir'));
    await tester.pumpAndSettle();

    expect(find.byType(ListeningPage), findsOneWidget);
    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    final seen = await _walk(tester, 10);
    final ids = [for (final c in seen) c.id];
    expect(ids.toSet(), hasLength(10));
    expect(n5, containsAll(ids));
    expect(ids.toSet().intersection(other.toSet()), isEmpty);
    expect(_page(tester).deck.name, 'Japonês N5');
    expect(seen.map((c) => c.deckId).toSet(), {_page(tester).deck.id});
    expect(find.text('10 de 10 acertos'), findsOneWidget);
  });

  testWidgets('OUVIR-02 cartões na data primeiro e completa até 10', (tester) async {
    final db = openDb();
    // 13 elegíveis: os de índice 4, 8 e 11 revisados há 30 dias (na data hoje),
    // os outros revisados hoje (fora da data).
    const dueAt = {4, 8, 11};
    final n5 = await _deck(db, 'Japonês N5', _words,
        (i) => dueAt.contains(i) ? DateTime(2026, 10, 24, 10) : DateTime(2026, 11, 23, 9));
    final due = {for (final i in dueAt) n5[i]};
    // Outro deck japonês com cartões na data: não entram.
    await _deck(db, 'Kanji', _others, (_) => DateTime(2026, 10, 24, 10));
    await pumpApp(tester, db, now: today, random: Random(7));

    await tester.tap(buttonIn('Japonês N5', 'Rodada de ouvir'));
    await tester.pumpAndSettle();

    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    final seen = await _walk(tester, 10);
    final ids = [for (final c in seen) c.id];
    // Os 3 na data nas 3 primeiras palavras; depois 7 de fora da data do deck.
    expect(ids.take(3).toSet(), due);
    expect(ids.skip(3), hasLength(7));
    expect(ids.skip(3).toSet().intersection(due), isEmpty);
    expect(n5, containsAll(ids));
    expect(ids.toSet(), hasLength(10));
  });
}
