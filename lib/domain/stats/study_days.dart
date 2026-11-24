import 'package:drift/drift.dart';

import '../../data/database.dart';
import 'streak.dart';

/// Dias locais estudados (SEQ-01): a união das datas que o banco já guarda com `study_days`,
/// onde fala, ouvir e escrita gravam o dia.
class StudyDays {
  StudyDays(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Meia-noite local do dia de [at].
  static DateTime dayOf(DateTime at) {
    final local = at.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Grava o dia local de [at]; o mesmo dia não se repete.
  Future<void> mark(DateTime at) => _db
      .into(_db.studyDays)
      .insert(StudyDaysCompanion.insert(day: dayOf(at)), mode: InsertMode.insertOrIgnore);

  /// Grava o dia de hoje (fala e ouvir: SEQ-02, SEQ-03).
  Future<void> markToday() => mark(_now());

  /// Revisões e treinos, lições concluídas, quiz de kana, kanji escritos, frases salvas e `study_days`.
  Future<Set<DateTime>> days() async {
    final dates = [
      ...await _column(_db.reviews, _db.reviews.reviewedAt),
      ...await _column(_db.completedLessons, _db.completedLessons.completedAt),
      ...await _column(_db.kanaQuizAttempts, _db.kanaQuizAttempts.answeredAt),
      ...await _column(_db.writtenKanji, _db.writtenKanji.lastWrittenAt),
      ...await _column(_db.writtenSentences, _db.writtenSentences.savedAt),
      ...await _column(_db.studyDays, _db.studyDays.day),
    ];
    return {for (final d in dates) dayOf(d)};
  }

  Future<bool> studiedToday() async => (await days()).contains(dayOf(_now()));

  /// Sequência atual e recorde até hoje (SEQ-04, SEQ-05).
  Future<Streak> streak() async => Streak.from(await days(), dayOf(_now()));

  Future<List<DateTime>> _column(TableInfo<Table, dynamic> table, GeneratedColumn<DateTime> column) async {
    final query = _db.selectOnly(table)..addColumns([column]);
    return [for (final row in await query.get()) row.read(column)!];
  }
}
