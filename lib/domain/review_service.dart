import '../data/database.dart';

/// Grava cada resposta da revisão no momento em que é dada (REV-05, REV-07).
class ReviewService {
  ReviewService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<void> record(int cardId, {required bool correct}) async {
    await _db.into(_db.reviews).insert(ReviewsCompanion.insert(
          cardId: cardId,
          grade: correct ? Grade.good : Grade.again,
          reviewedAt: _now(),
        ));
  }
}
