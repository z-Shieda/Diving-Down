import 'package:drift/drift.dart';

import '../../data/database.dart';
import '../deck_service.dart';
import 'exercise_session.dart';

/// Conclui uma lição: SRS-11 a SRS-15 e a marca de concluída (EXE-05, LES-03).
class LessonCompletionService {
  LessonCompletionService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// O deck das palavras das lições (SRS-11).
  static const deckName = 'Lições de japonês';

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Cria os cartões que faltam, grava a resposta de cada palavra como revisão
  /// e marca [lessonKey] como concluída, tudo ou nada.
  ///
  /// Exercício sem terminar não grava nada e lança [StateError] (SRS-15).
  Future<void> complete(String lessonKey, ExerciseSession session) async {
    if (!session.finished) throw StateError('o exercício não terminou');
    final now = _now();
    await _db.transaction(() async {
      final deckId = await _deckId(now);
      for (final answer in session.answers) {
        final word = answer.word;
        final existing = await (_db.select(_db.cards)
              ..where((c) => c.deckId.equals(deckId) & c.front.equals(word.writing) & c.reading.equals(word.kana))
              ..orderBy([(c) => OrderingTerm(expression: c.id)])
              ..limit(1))
            .getSingleOrNull();
        final cardId = existing?.id ??
            await _db.into(_db.cards).insert(CardsCompanion.insert(
                  deckId: deckId,
                  front: word.writing,
                  back: word.translation,
                  reading: Value(word.kana),
                  createdAt: now,
                ));
        await _db.into(_db.reviews).insert(ReviewsCompanion.insert(
              cardId: cardId,
              grade: answer.correct ? Grade.good : Grade.again,
              reviewedAt: now,
            ));
      }
      await _db.into(_db.completedLessons).insertOnConflictUpdate(
            CompletedLessonsCompanion.insert(lessonKey: lessonKey, completedAt: now),
          );
    });
  }

  /// O deck "Lições de japonês", criado em japonês quando não existe (SRS-13).
  Future<int> _deckId(DateTime now) async {
    final key = DeckService.normalizeName(deckName);
    for (final deck in await _db.select(_db.decks).get()) {
      if (DeckService.normalizeName(deck.name) == key) return deck.id;
    }
    return _db.into(_db.decks).insert(DecksCompanion.insert(
          name: deckName,
          language: DeckLanguage.ja,
          createdAt: now,
        ));
  }
}
