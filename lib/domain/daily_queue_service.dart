import 'dart:math';

import 'package:drift/drift.dart';

import '../data/database.dart';
import 'scheduler.dart';

/// Fila do dia de um deck: vencidos e novos dentro do limite (DAY-01 a DAY-03).
class DailyQueueService {
  DailyQueueService(this._db, {DateTime Function()? now, this._random})
      : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;
  final Random? _random;

  Future<List<Card>> queueFor(int deckId) async {
    final deck = await (_db.select(_db.decks)..where((d) => d.id.equals(deckId))).getSingle();
    final scan = await _scan(deckId);
    final newSlots = max(0, deck.newCardsPerDay - scan.newAnsweredToday);
    return [...scan.due, ...scan.fresh.take(newSlots)]..shuffle(_random);
  }

  /// OUVIR-02, OUVIR-15: os cartões do deck na data hoje (não novos, com a
  /// próxima data até hoje), pela mesma conta dos vencidos de [queueFor].
  Future<Set<int>> dueCardIds(int deckId) async =>
      {for (final card in (await _scan(deckId)).due) card.id};

  /// Separa os cartões do deck em vencidos e novos, e conta os novos
  /// respondidos hoje (NEW-05).
  Future<({List<Card> due, List<Card> fresh, int newAnsweredToday})> _scan(int deckId) async {
    // NEW-04: os novos entram por ordem de criação.
    final cards = await (_db.select(_db.cards)
          ..where((c) => c.deckId.equals(deckId))
          ..orderBy([
            (c) => OrderingTerm(expression: c.createdAt),
            (c) => OrderingTerm(expression: c.id),
          ]))
        .get();
    final reviewsByCard = await _reviewsByCard(deckId);

    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final due = <Card>[];
    final fresh = <Card>[];
    var newAnsweredToday = 0;
    for (final card in cards) {
      final schedule = Scheduler.fromHistory(reviewsByCard[card.id] ?? const []);
      if (schedule.isNew) {
        fresh.add(card);
        continue;
      }
      if (schedule.firstDay == today) newAnsweredToday++; // NEW-05
      if (!schedule.nextDate!.isAfter(today)) due.add(card);
    }
    return (due: due, fresh: fresh, newAnsweredToday: newAnsweredToday);
  }

  /// DAY-08: o tamanho da fila que a revisão montaria agora.
  Future<int> countFor(int deckId) async => (await queueFor(deckId)).length;

  /// Todas as revisões do deck em uma consulta, não uma por cartão.
  Future<Map<int, List<Review>>> _reviewsByCard(int deckId) async {
    final cardIds = _db.selectOnly(_db.cards)
      ..addColumns([_db.cards.id])
      ..where(_db.cards.deckId.equals(deckId));
    final reviews = await (_db.select(_db.reviews)..where((r) => r.cardId.isInQuery(cardIds))).get();
    final byCard = <int, List<Review>>{};
    for (final review in reviews) {
      byCard.putIfAbsent(review.cardId, () => []).add(review);
    }
    return byCard;
  }
}
