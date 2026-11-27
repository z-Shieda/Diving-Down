import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tabelas exatas do schema 3, como a 003 as criava.
const schema3 = [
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

final createdAt = DateTime(2026, 11, 8, 7, 30, 10);
final reviewedAt = DateTime(2026, 11, 9, 22, 10, 45);
final completedAt = DateTime(2026, 11, 11, 9, 0, 0);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Roda o SQL da 003 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema3Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 3;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema3) {
      await executor.runCustom(statement);
    }
    await executor.runCustom(
        'INSERT INTO decks (id, name, language, created_at, new_cards_per_day) VALUES '
        "(4, 'Japonês N5', 'ja', ${seconds(createdAt)}, 15), "
        "(9, 'Lições', 'ja', ${seconds(createdAt)}, 20)");
    await executor.runCustom(
        'INSERT INTO cards (id, deck_id, front, back, reading, created_at) VALUES '
        "(30, 4, '水', 'água', 'みず', ${seconds(createdAt)}), "
        "(31, 9, '今日', 'hoje', 'きょう', ${seconds(createdAt)})");
    await executor.runCustom(
        'INSERT INTO reviews (id, card_id, grade, is_practice, reviewed_at) VALUES '
        "(70, 30, 'hard', 0, ${seconds(reviewedAt)}), "
        "(71, 31, 'easy', 1, ${seconds(reviewedAt)})");
    await executor.runCustom(
        'INSERT INTO lessons (id, title, language, created_at) VALUES '
        "(2, 'Lição do Claude', 'ja', ${seconds(createdAt)})");
    await executor.runCustom(
        'INSERT INTO lesson_words (id, lesson_id, position, writing, kana, translation, example, example_translation) VALUES '
        "(5, 2, 0, '今日', 'きょう', 'hoje', '今日は暑いです。', 'Hoje está quente.')");
    await executor.runCustom(
        'INSERT INTO completed_lessons (lesson_key, completed_at) VALUES '
        "('pack:1', ${seconds(completedAt)}), ('imported:2', ${seconds(completedAt)})");
    await executor.runCustom('PRAGMA user_version = 3');
  }
}

/// Cria o banco no schema 3 num arquivo real e o abre no app atual.
Future<AppDatabase> openFrom3() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig4');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema3Writer());
  await old.close();

  final db = AppDatabase(NativeDatabase(file));
  addTearDown(db.close);
  return db;
}

void main() {
  test('CAT-03 migração do schema 3 mantém os dados e deixa catalog_id nulo em todo deck', () async {
    final db = await openFrom3();

    final decks = await (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
    expect(decks.map((d) => (d.id, d.name, d.language, d.createdAt, d.newCardsPerDay, d.catalogId)), [
      (4, 'Japonês N5', DeckLanguage.ja, createdAt, 15, null),
      (9, 'Lições', DeckLanguage.ja, createdAt, 20, null),
    ]);
    final cards = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(cards.map((c) => (c.id, c.deckId, c.front, c.back, c.reading, c.createdAt)), [
      (30, 4, '水', 'água', 'みず', createdAt),
      (31, 9, '今日', 'hoje', 'きょう', createdAt),
    ]);
    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.grade, r.isPractice, r.reviewedAt)), [
      (70, 30, Grade.hard, false, reviewedAt),
      (71, 31, Grade.easy, true, reviewedAt),
    ]);
    final lessons = await db.select(db.lessons).get();
    expect(lessons.map((l) => (l.id, l.title, l.language, l.createdAt)), [
      (2, 'Lição do Claude', 'ja', createdAt),
    ]);
    final words = await db.select(db.lessonWords).get();
    expect(words.map((w) => (w.id, w.lessonId, w.position, w.writing, w.kana, w.translation, w.example, w.exampleTranslation)), [
      (5, 2, 0, '今日', 'きょう', 'hoje', '今日は暑いです。', 'Hoje está quente.'),
    ]);
    final done = await (db.select(db.completedLessons)..orderBy([(c) => OrderingTerm(expression: c.lessonKey)])).get();
    expect(done.map((c) => (c.lessonKey, c.completedAt)), [
      // 004 (schema 8): a chave da lição importada passa a `imported:<uuid>`.
      ('imported:${lessons.single.uuid}', completedAt),
      ('pack:1', completedAt),
    ]);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 8);
  });

  test('CAT-03 coluna catalog_id do schema 4 grava a origem do catálogo', () async {
    final db = await openFrom3();

    final id = await db.into(db.decks).insert(DecksCompanion.insert(
          name: 'Hiragana',
          language: DeckLanguage.ja,
          createdAt: createdAt,
          catalogId: const Value('hiragana'),
        ));
    final deck = await (db.select(db.decks)..where((d) => d.id.equals(id))).getSingle();
    expect(deck.catalogId, 'hiragana');
  });
}
