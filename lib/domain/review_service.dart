import 'package:drift/drift.dart';

import '../data/database.dart';

/// Grava cada resposta da revisão no momento em que é dada (REV-05, REV-07).
class ReviewService {
  ReviewService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// [practice] marca a resposta como treino livre (DAY-06).
  Future<void> record(int cardId, Grade grade, {bool practice = false}) async {
    await _db.into(_db.reviews).insert(ReviewsCompanion.insert(
          cardId: cardId,
          grade: grade,
          isPractice: Value(practice),
          reviewedAt: _now(),
        ));
  }
}
