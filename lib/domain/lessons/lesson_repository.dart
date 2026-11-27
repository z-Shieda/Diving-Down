import 'dart:convert';

import 'package:drift/drift.dart';

import '../../data/database.dart';
import 'lesson_file.dart';

/// Uma fonte do conteúdo do pacote (CRED-01).
class PackSource {
  const PackSource({required this.name, required this.license, required this.site});

  final String name;
  final String license;
  final String site;

  /// Fontes de várias listas, sem repetir pelo nome: a primeira de cada nome, na ordem.
  static List<PackSource> merge(List<List<PackSource>> lists) {
    final seen = <String>{};
    return [
      for (final list in lists)
        for (final s in list)
          if (seen.add(s.name)) s,
    ];
  }
}

/// O pacote embutido: lições em ordem e as fontes do conteúdo.
class LessonPack {
  const LessonPack({required this.lessons, required this.sources});

  final List<Lesson> lessons;
  final List<PackSource> sources;

  /// Soma pacotes: as lições de cada um em sequência, então `pack:<n>` dos primeiros
  /// não muda (PACK2-05); fontes sem repetir pelo nome.
  static LessonPack combine(List<LessonPack> packs) => LessonPack(
        lessons: [for (final p in packs) ...p.lessons],
        sources: PackSource.merge([for (final p in packs) p.sources]),
      );

  /// Lê o texto do asset: `licoes` no formato do arquivo de lição e `fontes`.
  static LessonPack parse(String text) {
    final root = jsonDecode(text) as Map<String, Object?>;
    return LessonPack(
      lessons: [for (final l in root['licoes'] as List<Object?>) LessonFile.fromJson(l)],
      sources: [
        for (final s in (root['fontes'] as List<Object?>).cast<Map<String, Object?>>())
          PackSource(name: s['nome'] as String, license: s['licenca'] as String, site: s['site'] as String),
      ],
    );
  }
}

/// Uma linha da lista de lições (LES-01 a LES-03).
class LessonEntry {
  const LessonEntry({required this.key, required this.title, required this.wordCount, required this.completed});

  /// `pack:<n>` (n a partir de 1) ou `imported:<uuid>`.
  final String key;
  final String title;
  final int wordCount;
  final bool completed;
}

/// Lições do pacote primeiro, importadas depois (LES-02), com a marca de concluída.
class LessonRepository {
  LessonRepository(this._db, this._pack);

  final AppDatabase _db;
  final LessonPack _pack;

  Future<List<LessonEntry>> list() async {
    final done = {for (final c in await _db.select(_db.completedLessons).get()) c.lessonKey};
    final imported = await (_db.select(_db.lessons)..orderBy([(l) => OrderingTerm(expression: l.id)])).get();
    final count = _db.lessonWords.id.count();
    final counts = {
      for (final row in await (_db.selectOnly(_db.lessonWords)
            ..addColumns([_db.lessonWords.lessonId, count])
            ..groupBy([_db.lessonWords.lessonId]))
          .get())
        row.read(_db.lessonWords.lessonId)!: row.read(count)!,
    };

    LessonEntry entry(String key, String title, int words) =>
        LessonEntry(key: key, title: title, wordCount: words, completed: done.contains(key));
    return [
      for (var i = 0; i < _pack.lessons.length; i++)
        entry('pack:${i + 1}', _pack.lessons[i].title, _pack.lessons[i].words.length),
      for (final l in imported) entry('imported:${l.uuid}', l.title, counts[l.id] ?? 0),
    ];
  }

  /// A lição de [key], com as palavras em ordem. Chave desconhecida: [ArgumentError].
  Future<Lesson> load(String key) async {
    final pack = RegExp(r'^pack:(\d+)$').firstMatch(key);
    if (pack != null) {
      final n = int.parse(pack.group(1)!);
      if (n < 1 || n > _pack.lessons.length) throw ArgumentError.value(key, 'key');
      return _pack.lessons[n - 1];
    }
    final imported = RegExp(r'^imported:(.+)$').firstMatch(key);
    if (imported == null) throw ArgumentError.value(key, 'key');
    final lesson =
        await (_db.select(_db.lessons)..where((l) => l.uuid.equals(imported.group(1)!))).getSingleOrNull();
    if (lesson == null) throw ArgumentError.value(key, 'key');
    final id = lesson.id;
    final words = await (_db.select(_db.lessonWords)
          ..where((w) => w.lessonId.equals(id))
          ..orderBy([(w) => OrderingTerm(expression: w.position)]))
        .get();
    return Lesson(
      title: lesson.title,
      language: lesson.language,
      words: [
        for (final w in words)
          LessonWord(
            writing: w.writing,
            kana: w.kana,
            translation: w.translation,
            example: w.example,
            exampleTranslation: w.exampleTranslation,
          ),
      ],
    );
  }
}
