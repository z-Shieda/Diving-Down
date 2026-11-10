import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DATA-02 dados continuam após fechar e reabrir', () async {
    final dir = await Directory.systemTemp.createTemp('diving_down_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');
    final when = DateTime(2026, 11, 9, 14, 30, 5);

    // Primeira abertura: grava um deck, um cartão e uma revisão.
    final first = AppDatabase(NativeDatabase(file));
    final deckId = await first.into(first.decks).insert(DecksCompanion.insert(
      name: 'Japonês N5',
      language: DeckLanguage.ja,
      createdAt: when,
    ));
    final cardId = await first.into(first.cards).insert(CardsCompanion.insert(
      deckId: deckId,
      front: 'ありがとう',
      back: 'obrigado',
      reading: const Value('arigatou'),
      createdAt: when,
    ));
    await first.into(first.reviews).insert(ReviewsCompanion.insert(
      cardId: cardId,
      grade: Grade.good,
      reviewedAt: when,
    ));
    await first.close();

    // Segunda abertura do mesmo arquivo: os mesmos dados voltam.
    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);

    final decks = await second.select(second.decks).get();
    expect(decks, hasLength(1));
    expect(decks.single.id, deckId);
    expect(decks.single.name, 'Japonês N5');
    expect(decks.single.language, DeckLanguage.ja);
    expect(decks.single.createdAt, when);

    final cards = await second.select(second.cards).get();
    expect(cards, hasLength(1));
    expect(cards.single.id, cardId);
    expect(cards.single.deckId, deckId);
    expect(cards.single.front, 'ありがとう');
    expect(cards.single.back, 'obrigado');
    expect(cards.single.reading, 'arigatou');

    final reviews = await second.select(second.reviews).get();
    expect(reviews, hasLength(1));
    expect(reviews.single.cardId, cardId);
    expect(reviews.single.grade, Grade.good);
    expect(reviews.single.reviewedAt, when);
  });
}
