import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/review_session.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late List<Card> cards;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final cardService = CardService(db);
    cards = [
      await cardService.add(deck.id, 'ありがとう', 'obrigado', 'arigatou'),
      await cardService.add(deck.id, '漢字', 'kanji', null),
      await cardService.add(deck.id, '水', 'água', 'mizu'),
    ];
  });

  Future<List<Review>> reviews() =>
      (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();

  test('REV-05 resposta grava revisão', () async {
    var clock = DateTime(2026, 11, 9, 17, 30, 5);
    final service = ReviewService(db, now: () => clock);

    await service.record(cards[1].id, correct: true);
    clock = DateTime(2026, 11, 9, 17, 30, 42);
    await service.record(cards[2].id, correct: false);

    final rows = await reviews();
    expect(rows, hasLength(2));
    expect(rows[0].cardId, cards[1].id);
    expect(rows[0].grade, Grade.good);
    expect(rows[0].reviewedAt, DateTime(2026, 11, 9, 17, 30, 5));
    expect(rows[1].cardId, cards[2].id);
    expect(rows[1].grade, Grade.again);
    expect(rows[1].reviewedAt, DateTime(2026, 11, 9, 17, 30, 42));
  });

  test('REV-07 sair no meio mantém revisões', () async {
    final service = ReviewService(db, now: () => DateTime(2026, 11, 9, 18));
    final session = ReviewSession(cards, random: Random(5));

    final first = session.current!;
    session.answer(correct: false);
    await service.record(first.id, correct: false);
    final second = session.current!;
    session.answer(correct: true);
    await service.record(second.id, correct: true);
    // O usuário sai: a sessão é abandonada com cartões ainda na fila.
    expect(session.finished, isFalse);

    final rows = await reviews();
    expect(rows.map((r) => (r.cardId, r.grade)), [(first.id, Grade.again), (second.id, Grade.good)]);
  });
}
