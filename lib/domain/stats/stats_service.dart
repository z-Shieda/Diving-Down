import 'package:drift/drift.dart';

import '../../data/database.dart';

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
}
