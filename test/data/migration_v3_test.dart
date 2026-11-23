import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tabelas exatas do schema 2, como a 002 as criava.
const schema2 = [
  'CREATE TABLE IF NOT EXISTS "decks" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"name" TEXT NOT NULL, "language" TEXT NOT NULL, "created_at" INTEGER NOT NULL, '
      '"new_cards_per_day" INTEGER NOT NULL DEFAULT 20);',
  'CREATE TABLE IF NOT EXISTS "cards" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"deck_id" INTEGER NOT NULL REFERENCES decks (id), "front" TEXT NOT NULL, '
      '"back" TEXT NOT NULL, "reading" TEXT NULL, "created_at" INTEGER NOT NULL);',
  'CREATE TABLE IF NOT EXISTS "reviews" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"card_id" INTEGER NOT NULL REFERENCES cards (id), "grade" TEXT NOT NULL, '
      '"is_practice" INTEGER NOT NULL DEFAULT 0 CHECK ("is_practice" IN (0, 1)), '
      '"reviewed_at" INTEGER NOT NULL);',
  'CREATE INDEX reviews_card_id ON reviews (card_id);',
];

final createdAt = DateTime(2026, 11, 5, 7, 30, 10);
final reviewedAt = DateTime(2026, 11, 6, 22, 10, 45);
final completedAt = DateTime(2026, 11, 12, 9, 0, 0);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Roda o SQL da 002 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema2Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 2;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema2) {
      await executor.runCustom(statement);
    }
    await executor.runCustom(
        'INSERT INTO decks (id, name, language, created_at, new_cards_per_day) VALUES '
        "(4, 'Japonês N5', 'ja', ${seconds(createdAt)}, 15), "
        "(9, 'Inglês', 'en', ${seconds(createdAt)}, 20)");
    await executor.runCustom(
        'INSERT INTO cards (id, deck_id, front, back, reading, created_at) VALUES '
        "(30, 4, '水', 'água', 'みず', ${seconds(createdAt)}), "
        "(31, 9, 'dog', 'cachorro', NULL, ${seconds(createdAt)})");
    await executor.runCustom(
        'INSERT INTO reviews (id, card_id, grade, is_practice, reviewed_at) VALUES '
        "(70, 30, 'hard', 0, ${seconds(reviewedAt)}), "
        "(71, 31, 'easy', 1, ${seconds(reviewedAt)})");
    await executor.runCustom('PRAGMA user_version = 2');
  }
}

/// Cria o banco no schema 2 num arquivo real e o abre no app atual.
Future<AppDatabase> openFrom2() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig3');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema2Writer());
  await old.close();

  final db = AppDatabase(NativeDatabase(file));
  addTearDown(db.close);
  return db;
}

void main() {
  test('LES-02 migração do schema 2 mantém os dados e cria as tabelas de lições vazias', () async {
    final db = await openFrom2();

    final decks = await (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
    expect(decks.map((d) => (d.id, d.name, d.language, d.createdAt, d.newCardsPerDay)), [
      (4, 'Japonês N5', DeckLanguage.ja, createdAt, 15),
      (9, 'Inglês', DeckLanguage.en, createdAt, 20),
    ]);
    final cards = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(cards.map((c) => (c.id, c.deckId, c.front, c.back, c.reading, c.createdAt)), [
      (30, 4, '水', 'água', 'みず', createdAt),
      (31, 9, 'dog', 'cachorro', null, createdAt),
    ]);
    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.grade, r.isPractice, r.reviewedAt)), [
      (70, 30, Grade.hard, false, reviewedAt),
      (71, 31, Grade.easy, true, reviewedAt),
    ]);

    expect(await db.select(db.lessons).get(), isEmpty);
    expect(await db.select(db.lessonWords).get(), isEmpty);
    expect(await db.select(db.completedLessons).get(), isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 7);
  });

  test('LES-03 tabelas novas do schema 3 gravam lição, palavras e conclusão', () async {
    final db = await openFrom2();

    final lessonId = await db.into(db.lessons).insert(LessonsCompanion.insert(
          title: 'Lição do Claude',
          language: 'ja',
          createdAt: createdAt,
        ));
    await db.into(db.lessonWords).insert(LessonWordsCompanion.insert(
          lessonId: lessonId,
          position: 0,
          writing: '今日',
          kana: 'きょう',
          translation: 'hoje',
          example: const Value('今日は暑いです。'),
          exampleTranslation: const Value('Hoje está quente.'),
        ));
    await db.into(db.completedLessons).insert(CompletedLessonsCompanion.insert(
          lessonKey: 'imported:$lessonId',
          completedAt: completedAt,
        ));

    final words = await db.select(db.lessonWords).get();
    expect(words.map((w) => (w.lessonId, w.position, w.writing, w.kana, w.translation, w.example, w.exampleTranslation)), [
      (lessonId, 0, '今日', 'きょう', 'hoje', '今日は暑いです。', 'Hoje está quente.'),
    ]);
    final done = await db.select(db.completedLessons).get();
    expect(done.map((c) => (c.lessonKey, c.completedAt)), [('imported:$lessonId', completedAt)]);

    // A chave da conclusão é única, e a palavra precisa de uma lição que existe.
    await expectLater(
      db.into(db.completedLessons).insert(CompletedLessonsCompanion.insert(
            lessonKey: 'imported:$lessonId',
            completedAt: completedAt,
          )),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      db.into(db.lessonWords).insert(LessonWordsCompanion.insert(
            lessonId: 999,
            position: 0,
            writing: '水',
            kana: 'みず',
            translation: 'água',
          )),
      throwsA(isA<SqliteException>()),
    );
  });
}
