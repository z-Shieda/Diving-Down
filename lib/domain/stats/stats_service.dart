import 'package:drift/drift.dart';

import '../../data/database.dart';
import '../scheduler.dart';

/// Respostas de revisão e treino e quantas não foram "De novo" (STAT-05).
class Answers {
  const Answers({required this.total, required this.correct});

  final int total;
  final int correct;

  /// Acerto em porcentagem inteira arredondada; nulo sem respostas (STAT-12, STAT-14).
  int? get percent => total == 0 ? null : (correct * 100 / total).round();

  static Answers sum(Iterable<Answers> items) => Answers(
        total: items.fold(0, (s, a) => s + a.total),
        correct: items.fold(0, (s, a) => s + a.correct),
      );
}

/// Respostas de um dia local do gráfico (STAT-04, STAT-06).
class DayAnswers extends Answers {
  const DayAnswers({required this.day, required super.total, required super.correct});

  final DateTime day;
}

/// Cartões novos (sem revisão da agenda), aprendendo (intervalo < 21) e maduros (≥ 21) (STAT-07).
class CardStates {
  const CardStates({this.fresh = 0, this.learning = 0, this.mature = 0});

  /// Intervalo a partir do qual o cartão é maduro.
  static const matureDays = 21;

  final int fresh;
  final int learning;
  final int mature;

  CardStates add(CardSchedule schedule) => schedule.isNew
      ? CardStates(fresh: fresh + 1, learning: learning, mature: mature)
      : schedule.state.interval < matureDays
          ? CardStates(fresh: fresh, learning: learning + 1, mature: mature)
          : CardStates(fresh: fresh, learning: learning, mature: mature + 1);
}

/// Números da tela de estatísticas; [deckId] nulo é "Todos os decks" (STAT-02, STAT-11).
class StatsService {
  StatsService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  DateTime get _today {
    final now = _now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Um item por dia de hoje-29 a hoje, com as respostas da agenda e do treino (STAT-04).
  Future<List<DayAnswers>> last30Days({int? deckId}) async {
    final today = _today;
    final days = [for (var i = 29; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
    final end = DateTime(today.year, today.month, today.day + 1);

    final query = _db.select(_db.reviews).join([
      innerJoin(_db.cards, _db.cards.id.equalsExp(_db.reviews.cardId)),
    ])
      ..where(_db.reviews.reviewedAt.isBiggerOrEqualValue(days.first) & _db.reviews.reviewedAt.isSmallerThanValue(end));
    if (deckId != null) query.where(_db.cards.deckId.equals(deckId));

    final total = <DateTime, int>{};
    final correct = <DateTime, int>{};
    for (final row in await query.get()) {
      final review = row.readTable(_db.reviews);
      final at = review.reviewedAt.toLocal();
      final day = DateTime(at.year, at.month, at.day);
      total[day] = (total[day] ?? 0) + 1;
      if (review.grade != Grade.again) correct[day] = (correct[day] ?? 0) + 1;
    }
    return [for (final d in days) DayAnswers(day: d, total: total[d] ?? 0, correct: correct[d] ?? 0)];
  }

  /// Estado de cada cartão pela agenda da revisão, sem os treinos (STAT-07, STAT-10).
  Future<CardStates> cardStates({int? deckId}) async {
    var states = const CardStates();
    for (final (_, schedule) in await _schedules(deckId: deckId)) {
      states = states.add(schedule);
    }
    return states;
  }

  /// Estados de cada deck, inclusive os sem cartões (STAT-08, STAT-13).
  Future<Map<int, CardStates>> cardStatesByDeck() async {
    final decks = await _db.select(_db.decks).get();
    final byDeck = {for (final d in decks) d.id: const CardStates()};
    for (final (deckId, schedule) in await _schedules()) {
      byDeck[deckId] = byDeck[deckId]!.add(schedule);
    }
    return byDeck;
  }

  /// Cartões já revisados que vencem em cada dia de hoje a hoje+6; os atrasados contam em hoje e os novos
  /// ficam de fora (STAT-09, STAT-10).
  Future<List<int>> forecast({int? deckId}) async {
    final today = _today;
    final counts = List.filled(7, 0);
    for (final (_, schedule) in await _schedules(deckId: deckId)) {
      final next = schedule.nextDate;
      if (next == null) continue;
      final index = next.isBefore(today) ? 0 : _daysBetween(today, next);
      if (index < 7) counts[index]++;
    }
    return counts;
  }

  static int _daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Deck e agenda de cada cartão, calculada do histórico com `Scheduler.fromHistory` (AD-008).
  Future<List<(int, CardSchedule)>> _schedules({int? deckId}) async {
    final cardsQuery = _db.select(_db.cards);
    if (deckId != null) cardsQuery.where((c) => c.deckId.equals(deckId));
    final cards = await cardsQuery.get();

    final reviewsQuery = _db.select(_db.reviews).join([
      innerJoin(_db.cards, _db.cards.id.equalsExp(_db.reviews.cardId)),
    ]);
    if (deckId != null) reviewsQuery.where(_db.cards.deckId.equals(deckId));
    final history = <int, List<Review>>{};
    for (final row in await reviewsQuery.get()) {
      final review = row.readTable(_db.reviews);
      (history[review.cardId] ??= []).add(review);
    }
    return [for (final c in cards) (c.deckId, Scheduler.fromHistory(history[c.id] ?? const []))];
  }
}
