import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tabelas exatas do schema 4, como a 005 as deixava.
const schema4 = [
  'CREATE TABLE IF NOT EXISTS "decks" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"name" TEXT NOT NULL, "language" TEXT NOT NULL, "created_at" INTEGER NOT NULL, '
      '"new_cards_per_day" INTEGER NOT NULL DEFAULT 20, "catalog_id" TEXT NULL);',
  'CREATE TABLE IF NOT EXISTS "cards" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"deck_id" INTEGER NOT NULL REFERENCES decks (id), "front" TEXT NOT NULL, '
      '"back" TEXT NOT NULL, "reading" TEXT NULL, "created_at" INTEGER NOT NULL);',
  'CREATE TABLE IF NOT EXISTS "reviews" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"card_id" INTEGER NOT NULL REFERENCES cards (id), "grade" TEXT NOT NULL, '
      '"is_practice" INTEGER NOT NULL DEFAULT 0 CHECK ("is_practice" IN (0, 1)), '
      '"reviewed_at" INTEGER NOT NULL);',
  'CREATE TABLE IF NOT EXISTS "lessons" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"title" TEXT NOT NULL, "language" TEXT NOT NULL, "created_at" INTEGER NOT NULL);',
  'CREATE TABLE IF NOT EXISTS "lesson_words" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"lesson_id" INTEGER NOT NULL REFERENCES lessons (id), "position" INTEGER NOT NULL, '
      '"writing" TEXT NOT NULL, "kana" TEXT NOT NULL, "translation" TEXT NOT NULL, '
      '"example" TEXT NULL, "example_translation" TEXT NULL);',
  'CREATE TABLE IF NOT EXISTS "completed_lessons" ("lesson_key" TEXT NOT NULL, '
      '"completed_at" INTEGER NOT NULL, PRIMARY KEY ("lesson_key"));',
  'CREATE INDEX reviews_card_id ON reviews (card_id);',
];

final createdAt = DateTime(2026, 11, 12, 8, 15, 20);
final reviewedAt = DateTime(2026, 11, 12, 21, 40, 5);
final completedAt = DateTime(2026, 11, 12, 10, 0, 0);
final answeredAt = DateTime(2026, 11, 13, 9, 5, 30);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Roda o SQL da 005 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema4Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 4;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema4) {
      await executor.runCustom(statement);
    }
    await executor.runCustom(
        'INSERT INTO decks (id, name, language, created_at, new_cards_per_day, catalog_id) VALUES '
        "(3, 'Hiragana', 'ja', ${seconds(createdAt)}, 20, 'hiragana'), "
        "(8, 'Japonês N5', 'ja', ${seconds(createdAt)}, 15, NULL)");
    await executor.runCustom(
        'INSERT INTO cards (id, deck_id, front, back, reading, created_at) VALUES '
        "(40, 3, 'あ', 'a', NULL, ${seconds(createdAt)}), "
        "(41, 8, '水', 'água', 'みず', ${seconds(createdAt)})");
    await executor.runCustom(
        'INSERT INTO reviews (id, card_id, grade, is_practice, reviewed_at) VALUES '
        "(90, 40, 'good', 0, ${seconds(reviewedAt)}), "
        "(91, 41, 'again', 1, ${seconds(reviewedAt)})");
    await executor.runCustom(
        'INSERT INTO completed_lessons (lesson_key, completed_at) VALUES '
        "('pack:2', ${seconds(completedAt)})");
    await executor.runCustom('PRAGMA user_version = 4');
  }
}

/// Cria o banco no schema 4 num arquivo real e o abre no app atual.
Future<AppDatabase> openFrom4() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig5');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema4Writer());
  await old.close();

  final db = AppDatabase(NativeDatabase(file));
  addTearDown(db.close);
  return db;
}

void main() {
  test('QUIZ-07 migração do schema 4 mantém os dados e cria a tabela vazia do quiz de kana', () async {
    final db = await openFrom4();

    final decks = await (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
    expect(decks.map((d) => (d.id, d.name, d.language, d.createdAt, d.newCardsPerDay, d.catalogId)), [
      (3, 'Hiragana', DeckLanguage.ja, createdAt, 20, 'hiragana'),
      (8, 'Japonês N5', DeckLanguage.ja, createdAt, 15, null),
    ]);
    final cards = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(cards.map((c) => (c.id, c.deckId, c.front, c.back, c.reading, c.createdAt)), [
      (40, 3, 'あ', 'a', null, createdAt),
      (41, 8, '水', 'água', 'みず', createdAt),
    ]);
    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.grade, r.isPractice, r.reviewedAt)), [
      (90, 40, Grade.good, false, reviewedAt),
      (91, 41, Grade.again, true, reviewedAt),
    ]);
    final done = await db.select(db.completedLessons).get();
    expect(done.map((c) => (c.lessonKey, c.completedAt)), [('pack:2', completedAt)]);

    expect(await db.select(db.kanaQuizAttempts).get(), isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 7);
  });

  test('QUIZ-07 tabela do schema 5 grava kana, acerto e hora da resposta', () async {
    final db = await openFrom4();

    await db.into(db.kanaQuizAttempts).insert(KanaQuizAttemptsCompanion.insert(
          kana: 'ティ',
          correct: false,
          answeredAt: answeredAt,
        ));
    final rows = await db.select(db.kanaQuizAttempts).get();
    expect(rows.map((a) => (a.id, a.kana, a.correct, a.answeredAt)), [(1, 'ティ', false, answeredAt)]);
  });
}
