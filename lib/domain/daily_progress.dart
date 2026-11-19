import 'package:drift/drift.dart';

import '../data/database.dart';

/// Progresso do dia para a barra do lobby (LOBBY-49).
class DailyProgress {
  DailyProgress(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Cartões distintos, de todos os decks, com revisão da agenda registrada no dia local (sem o treino livre).
  Future<int> reviewedToday() async {
    final now = _now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    final cards = _db.reviews.cardId.count(distinct: true);
    final query = _db.selectOnly(_db.reviews)
      ..addColumns([cards])
      ..where(_db.reviews.reviewedAt.isBiggerOrEqualValue(start) & _db.reviews.reviewedAt.isSmallerThanValue(end) &
          _db.reviews.isPractice.equals(false));
    return (await query.getSingle()).read(cards) ?? 0;
  }

  /// Revisados ÷ (revisados + para hoje); 0 quando os dois são 0.
  static double fraction(int reviewed, int due) => reviewed + due == 0 ? 0 : reviewed / (reviewed + due);
}
