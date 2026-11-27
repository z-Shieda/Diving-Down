import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tabelas exatas do schema 1, como a 001 as criava.
const schema1 = [
  'CREATE TABLE IF NOT EXISTS "decks" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"name" TEXT NOT NULL, "language" TEXT NOT NULL, "created_at" INTEGER NOT NULL);',
  'CREATE TABLE IF NOT EXISTS "cards" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"deck_id" INTEGER NOT NULL REFERENCES decks (id), "front" TEXT NOT NULL, '
      '"back" TEXT NOT NULL, "reading" TEXT NULL, "created_at" INTEGER NOT NULL);',
  'CREATE TABLE IF NOT EXISTS "reviews" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"card_id" INTEGER NOT NULL REFERENCES cards (id), '
      '"correct" INTEGER NOT NULL CHECK ("correct" IN (0, 1)), '
      '"reviewed_at" INTEGER NOT NULL);',
];

final createdAt = DateTime(2026, 11, 1, 8, 15, 30);
final firstReview = DateTime(2026, 11, 2, 9, 0, 1);
final secondReview = DateTime(2026, 11, 3, 21, 45, 59);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Roda o SQL da 001 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema1Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema1) {
      await executor.runCustom(statement);
    }
    await executor.runCustom(
        "INSERT INTO decks (id, name, language, created_at) VALUES "
        "(3, 'Japonês N5', 'ja', ${seconds(createdAt)}), "
        "(7, 'Inglês', 'en', ${seconds(createdAt)})");
    await executor.runCustom(
        "INSERT INTO cards (id, deck_id, front, back, reading, created_at) VALUES "
        "(11, 3, 'ありがとう', 'obrigado', 'arigatou', ${seconds(createdAt)}), "
        "(12, 3, '水', 'água', NULL, ${seconds(createdAt)}), "
        "(20, 7, 'dog', 'cachorro', NULL, ${seconds(createdAt)})");
    await executor.runCustom(
        'INSERT INTO reviews (id, card_id, correct, reviewed_at) VALUES '
        '(5, 11, 1, ${seconds(firstReview)}), '
        '(6, 12, 0, ${seconds(secondReview)})');
    await executor.runCustom('PRAGMA user_version = 1');
  }
}

/// Cria o banco no schema 1 num arquivo real e o abre no app atual.
Future<AppDatabase> openMigrated() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema1Writer());
  await old.close();

  final db = AppDatabase(NativeDatabase(file));
  addTearDown(db.close);
  return db;
}

void main() {
  test('MIG-01 banco da 001 mantém os dados', () async {
    final db = await openMigrated();

    final decks = await (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
    expect(decks.map((d) => (d.id, d.name, d.language, d.createdAt)), [
      (3, 'Japonês N5', DeckLanguage.ja, createdAt),
      (7, 'Inglês', DeckLanguage.en, createdAt),
    ]);

    final cards = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(cards.map((c) => (c.id, c.deckId, c.front, c.back, c.reading, c.createdAt)), [
      (11, 3, 'ありがとう', 'obrigado', 'arigatou', createdAt),
      (12, 3, '水', 'água', null, createdAt),
      (20, 7, 'dog', 'cachorro', null, createdAt),
    ]);

    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.reviewedAt)), [
      (5, 11, firstReview),
      (6, 12, secondReview),
    ]);

    // O banco segue até a versão atual (4), com o índice e a chave estrangeira.
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 8);
    final index = await db
        .customSelect("SELECT tbl_name FROM sqlite_master WHERE type = 'index' AND name = 'reviews_card_id'")
        .getSingle();
    expect(index.read<String>('tbl_name'), 'reviews');
    await expectLater(
      db.into(db.reviews).insert(ReviewsCompanion.insert(
            cardId: 999,
            grade: Grade.good,
            reviewedAt: firstReview,
          )),
      throwsA(isA<SqliteException>()),
    );
  });

  test('SRS-09 revisão antiga vira Bom ou Errei', () async {
    final db = await openMigrated();

    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.cardId, r.grade, r.isPractice)), [
      (11, Grade.good, false),
      (12, Grade.again, false),
    ]);

    final decks = await db.select(db.decks).get();
    expect(decks.map((d) => d.newCardsPerDay), [20, 20]);
  });
}
