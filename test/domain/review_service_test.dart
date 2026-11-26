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

    await service.record(cards[1].id, Grade.good);
    clock = DateTime(2026, 11, 9, 17, 30, 42);
    await service.record(cards[2].id, Grade.again);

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
    session.answer(Grade.again);
    await service.record(first.id, Grade.again);
    final second = session.current!;
    session.answer(Grade.good);
    await service.record(second.id, Grade.good);
    // A usuária sai: a sessão é abandonada com cartões ainda na fila.
    expect(session.finished, isFalse);

    final rows = await reviews();
    expect(rows.map((r) => (r.cardId, r.grade)), [(first.id, Grade.again), (second.id, Grade.good)]);
  });

  test('ANS-04 serviço grava as quatro respostas e a marca de treino', () async {
    var clock = DateTime(2026, 11, 10, 8, 0, 1);
    final service = ReviewService(db, now: () => clock);

    await service.record(cards[0].id, Grade.again);
    clock = DateTime(2026, 11, 10, 8, 0, 2);
    await service.record(cards[1].id, Grade.hard);
    clock = DateTime(2026, 11, 10, 8, 0, 3);
    await service.record(cards[2].id, Grade.good, practice: false);
    clock = DateTime(2026, 11, 10, 8, 0, 4);
    await service.record(cards[0].id, Grade.easy, practice: true);

    final rows = await reviews();
    expect(rows.map((r) => (r.cardId, r.grade, r.isPractice, r.reviewedAt)), [
      (cards[0].id, Grade.again, false, DateTime(2026, 11, 10, 8, 0, 1)),
      (cards[1].id, Grade.hard, false, DateTime(2026, 11, 10, 8, 0, 2)),
      (cards[2].id, Grade.good, false, DateTime(2026, 11, 10, 8, 0, 3)),
      (cards[0].id, Grade.easy, true, DateTime(2026, 11, 10, 8, 0, 4)),
    ]);
  });
}
