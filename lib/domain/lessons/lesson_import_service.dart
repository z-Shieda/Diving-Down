import 'package:drift/drift.dart';

import '../../data/database.dart';
import '../deck_service.dart';
import '../import_service.dart';
import 'lesson_file.dart';
import 'lesson_repository.dart';

/// Grava uma lição importada no fim da lista (LFILE-01), com "(cópia)" (LFILE-04).
class LessonImportService {
  LessonImportService(this._db, this._pack, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final LessonPack _pack;
  final DateTime Function() _now;

  /// Lê [file] com [LessonFile.parse] e grava a lição, tudo ou nada.
  /// Arquivo inválido lança o [RuleError] da leitura e não grava nada (LFILE-02, LFILE-03).
  /// Devolve a chave `imported:<uuid>` e o título gravado.
  Future<({String key, String title})> importLesson(String file) async {
    final lesson = LessonFile.parse(file);
    return _db.transaction(() async {
      final titles = {
        for (final l in _pack.lessons) _key(l.title),
        for (final l in await _db.select(_db.lessons).get()) _key(l.title),
      };
      final title = await ImportService.freeNameBy(lesson.title.trim(), (t) async => titles.contains(_key(t)));
      final created = await _db.into(_db.lessons).insertReturning(LessonsCompanion.insert(
            title: title,
            language: lesson.language,
            createdAt: _now(),
            updatedAt: Value(_now().millisecondsSinceEpoch),
            updatedBy: Value(await _db.deviceId()),
          ));
      final id = created.id;
      for (var i = 0; i < lesson.words.length; i++) {
        final w = lesson.words[i];
        await _db.into(_db.lessonWords).insert(LessonWordsCompanion.insert(
              lessonId: id,
              position: i,
              writing: w.writing,
              kana: w.kana,
              translation: w.translation,
              example: Value(w.example),
              exampleTranslation: Value(w.exampleTranslation),
            ));
      }
      return (key: 'imported:${created.uuid}', title: title);
    });
  }

  /// Mesma comparação dos nomes de deck (DECK-04).
  static String _key(String title) => DeckService.normalizeName(title);
}
