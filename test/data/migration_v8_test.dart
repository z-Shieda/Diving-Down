import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'migration_v7_test.dart' show schema6;

/// Tabelas exatas do schema 7, como a 012 as deixava.
final schema7 = [
  ...schema6,
  'CREATE TABLE IF NOT EXISTS "study_days" ("day" INTEGER NOT NULL, PRIMARY KEY ("day"));',
];

final createdAt = DateTime(2026, 11, 12, 8, 15, 20);
final reviewedAt = DateTime(2026, 11, 12, 21, 40, 5);
final completedAt = DateTime(2026, 11, 12, 10, 0, 0);
final answeredAt = DateTime(2026, 11, 13, 9, 5, 30);
final savedAt = DateTime(2026, 11, 21, 9, 0, 0);
final writtenAt = DateTime(2026, 11, 22, 14, 30, 12);
final studied = DateTime(2026, 11, 23);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

final v4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

/// Roda o SQL da 012 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema7Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 7;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema7) {
      await executor.runCustom(statement);
    }
    final c = seconds(createdAt);
    await executor.runCustom(
        'INSERT INTO decks (id, name, language, created_at, new_cards_per_day, catalog_id) VALUES '
        "(3, 'Hiragana', 'ja', $c, 20, 'hiragana'), "
        "(8, 'Japonês N5', 'ja', $c, 15, NULL)");
    await executor.runCustom(
        'INSERT INTO cards (id, deck_id, front, back, reading, created_at) VALUES '
        "(40, 3, 'あ', 'a', NULL, $c), "
        "(41, 8, '今日', 'hoje', 'きょう', $c)");
    await executor.runCustom(
        'INSERT INTO reviews (id, card_id, grade, is_practice, reviewed_at) VALUES '
        "(90, 40, 'good', 0, ${seconds(reviewedAt)}), "
        "(91, 41, 'again', 1, ${seconds(reviewedAt)})");
    await executor.runCustom(
        'INSERT INTO lessons (id, title, language, created_at) VALUES '
        "(1, 'Lição do Claude', 'ja', $c), (2, 'Outra lição', 'ja', $c)");
    await executor.runCustom(
        'INSERT INTO lesson_words (id, lesson_id, position, writing, kana, translation, example, '
        'example_translation) VALUES '
        "(1, 2, 0, '今日', 'きょう', 'hoje', NULL, NULL)");
    await executor.runCustom(
        'INSERT INTO completed_lessons (lesson_key, completed_at) VALUES '
        "('imported:2', ${seconds(completedAt)}), ('pack:3', ${seconds(completedAt)})");
    await executor.runCustom(
        'INSERT INTO kana_quiz_attempts (id, kana, correct, answered_at) VALUES '
        "(5, 'あ', 1, ${seconds(answeredAt)}), (6, 'い', 0, ${seconds(answeredAt)})");
    await executor.runCustom(
        'INSERT INTO written_kanji (kanji, count, last_written_at) VALUES '
        "('日', 2, ${seconds(writtenAt)})");
    await executor.runCustom(
        'INSERT INTO written_sentences (id, body, saved_at) VALUES '
        "(7, '今日はいい天気', ${seconds(savedAt)})");
    await executor.runCustom('INSERT INTO study_days (day) VALUES (${seconds(studied)})');
    await executor.runCustom('PRAGMA user_version = 7');
  }
}

/// Cria o banco no schema 7 num arquivo real; devolve o arquivo para abrir no app atual.
Future<File> fileFrom7() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig8');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema7Writer());
  await old.close();
  return file;
}

void main() {
  test('MRG-06 migração 7 para 8 mantém dados e cria uuid', () async {
    final db = AppDatabase(NativeDatabase(await fileFrom7()));
    addTearDown(db.close);
    final ms = createdAt.millisecondsSinceEpoch;

    final decks = await (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
    expect(decks.map((d) => (d.id, d.name, d.language, d.createdAt, d.newCardsPerDay, d.catalogId)), [
      (3, 'Hiragana', DeckLanguage.ja, createdAt, 20, 'hiragana'),
      (8, 'Japonês N5', DeckLanguage.ja, createdAt, 15, null),
    ]);
    // Deck do catálogo: UUID v5 de `dd:catalogo:<catalogId>`; os outros, v4.
    expect(decks[0].uuid, const Uuid().v5(Namespace.url.value, 'dd:catalogo:hiragana'));
    expect(decks[0].uuid[14], '5');
    expect(decks[1].uuid, matches(v4));
    expect(decks.map((d) => (d.updatedAt, d.updatedBy)), [(ms, 'migracao'), (ms, 'migracao')]);

    final cards = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(cards.map((c) => (c.id, c.deckId, c.front, c.back, c.reading, c.createdAt)), [
      (40, 3, 'あ', 'a', null, createdAt),
      (41, 8, '今日', 'hoje', 'きょう', createdAt),
    ]);
    expect(cards.map((c) => (c.updatedAt, c.updatedBy)), [(ms, 'migracao'), (ms, 'migracao')]);

    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.grade, r.isPractice, r.reviewedAt)), [
      (90, 40, Grade.good, false, reviewedAt),
      (91, 41, Grade.again, true, reviewedAt),
    ]);

    final lessons = await (db.select(db.lessons)..orderBy([(l) => OrderingTerm(expression: l.id)])).get();
    expect(lessons.map((l) => (l.id, l.title, l.language, l.createdAt, l.updatedAt, l.updatedBy)), [
      (1, 'Lição do Claude', 'ja', createdAt, ms, 'migracao'),
      (2, 'Outra lição', 'ja', createdAt, ms, 'migracao'),
    ]);
    final words = await db.select(db.lessonWords).get();
    expect(words.map((w) => (w.lessonId, w.position, w.writing, w.kana, w.translation)), [
      (2, 0, '今日', 'きょう', 'hoje'),
    ]);

    // `imported:<id>` passa a `imported:<uuid>` da lição certa; `pack:<n>` não muda.
    final completed = await db.select(db.completedLessons).get();
    expect({for (final c in completed) c.lessonKey: c.completedAt}, {
      'imported:${lessons[1].uuid}': completedAt,
      'pack:3': completedAt,
    });

    final quiz = await (db.select(db.kanaQuizAttempts)..orderBy([(q) => OrderingTerm(expression: q.id)])).get();
    expect(quiz.map((q) => (q.id, q.kana, q.correct, q.answeredAt)), [
      (5, 'あ', true, answeredAt),
      (6, 'い', false, answeredAt),
    ]);
    final sentences = await db.select(db.writtenSentences).get();
    expect(sentences.map((s) => (s.id, s.body, s.savedAt)), [(7, '今日はいい天気', savedAt)]);
    final kanji = await db.select(db.writtenKanji).get();
    expect(kanji.map((k) => (k.kanji, k.count, k.lastWrittenAt)), [('日', 2, writtenAt)]);
    expect((await db.select(db.studyDays).get()).map((d) => d.day), [studied]);

    // Cada uuid é único e v4 (menos o deck do catálogo).
    final uuids = [
      for (final c in cards) c.uuid,
      for (final r in reviews) r.uuid,
      for (final l in lessons) l.uuid,
      for (final q in quiz) q.uuid,
      for (final s in sentences) s.uuid,
      decks[1].uuid,
    ];
    for (final u in uuids) {
      expect(u, matches(v4));
    }
    expect({...uuids, decks[0].uuid}.length, uuids.length + 1);

    final index = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'reviews_card_id'").get();
    expect(index, hasLength(1));
    expect(await db.select(db.otherWrittenKanji).get(), isEmpty);
    expect(await db.select(db.tombstones).get(), isEmpty);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 8);
  });

  test('MRG-06 depois da migração uuid repetido é recusado e inserts ganham uuid', () async {
    final db = AppDatabase(NativeDatabase(await fileFrom7()));
    addTearDown(db.close);
    final card = await db.select(db.cards).get().then((c) => c.first);

    final created = await db.into(db.cards).insertReturning(CardsCompanion.insert(
          deckId: 8,
          front: '明日',
          back: 'amanhã',
          createdAt: createdAt,
        ));
    expect(created.uuid, matches(v4));
    expect(created.uuid, isNot(card.uuid));

    await expectLater(
      db.into(db.cards).insert(CardsCompanion.insert(
            deckId: 8,
            front: 'x',
            back: 'y',
            createdAt: createdAt,
            uuid: Value(card.uuid),
          )),
      throwsA(isA<SqliteException>()),
    );
  });
}
