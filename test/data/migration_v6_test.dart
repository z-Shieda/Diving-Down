import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migration_v5_test.dart' show schema4;

/// Tabelas exatas do schema 5, como a 008 as deixava.
final schema5 = [
  ...schema4,
  'CREATE TABLE IF NOT EXISTS "kana_quiz_attempts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"kana" TEXT NOT NULL, "correct" INTEGER NOT NULL CHECK ("correct" IN (0, 1)), '
      '"answered_at" INTEGER NOT NULL);',
];

final createdAt = DateTime(2026, 11, 12, 8, 15, 20);
final reviewedAt = DateTime(2026, 11, 12, 21, 40, 5);
final completedAt = DateTime(2026, 11, 12, 10, 0, 0);
final answeredAt = DateTime(2026, 11, 13, 9, 5, 30);
final writtenAt = DateTime(2026, 11, 22, 14, 30, 12);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Roda o SQL da 008 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema5Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 5;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema5) {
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
        "(90, 40, 'good', 0, ${seconds(reviewedAt)})");
    await executor.runCustom(
        'INSERT INTO completed_lessons (lesson_key, completed_at) VALUES '
        "('pack:2', ${seconds(completedAt)})");
    await executor.runCustom(
        'INSERT INTO kana_quiz_attempts (id, kana, correct, answered_at) VALUES '
        "(7, 'ティ', 0, ${seconds(answeredAt)})");
    await executor.runCustom('PRAGMA user_version = 5');
  }
}

/// Cria o banco no schema 5 num arquivo real; devolve o arquivo para abrir no app atual.
Future<File> fileFrom5() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig6');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema5Writer());
  await old.close();
  return file;
}

void main() {
  test('HIST-07 migração do schema 5 mantém os dados e cria as tabelas vazias da escrita', () async {
    final db = AppDatabase(NativeDatabase(await fileFrom5()));
    addTearDown(db.close);

    final decks = await (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
    expect(decks.map((d) => (d.id, d.name, d.catalogId)), [(3, 'Hiragana', 'hiragana'), (8, 'Japonês N5', null)]);
    final cards = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(cards.map((c) => (c.id, c.deckId, c.front, c.back, c.reading)), [
      (40, 3, 'あ', 'a', null),
      (41, 8, '水', 'água', 'みず'),
    ]);
    final reviews = await db.select(db.reviews).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.grade, r.reviewedAt)), [(90, 40, Grade.good, reviewedAt)]);
    final done = await db.select(db.completedLessons).get();
    expect(done.map((c) => (c.lessonKey, c.completedAt)), [('pack:2', completedAt)]);
    final attempts = await db.select(db.kanaQuizAttempts).get();
    expect(attempts.map((a) => (a.id, a.kana, a.correct, a.answeredAt)), [(7, 'ティ', false, answeredAt)]);

    expect(await db.select(db.writtenKanji).get(), isEmpty);
    expect(await db.select(db.writtenSentences).get(), isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 8);
  });

  test('HIST-07 histórico persiste no banco', () async {
    final file = await fileFrom5();

    final first = AppDatabase(NativeDatabase(file));
    await first.into(first.writtenKanji).insert(
        WrittenKanjiCompanion.insert(kanji: '日', count: 3, lastWrittenAt: writtenAt));
    await first.into(first.writtenSentences).insert(
        WrittenSentencesCompanion.insert(body: '日本語を勉強します', savedAt: writtenAt));
    await first.close();

    // Fechar e abrir o app: o mesmo arquivo, outro AppDatabase.
    final again = AppDatabase(NativeDatabase(file));
    addTearDown(again.close);
    final kanji = await again.select(again.writtenKanji).get();
    expect(kanji.map((k) => (k.kanji, k.count, k.lastWrittenAt)), [('日', 3, writtenAt)]);
    final sentences = await again.select(again.writtenSentences).get();
    expect(sentences.map((s) => (s.body, s.savedAt)), [('日本語を勉強します', writtenAt)]);

    // O mesmo texto não entra duas vezes (FRASE-10 conta com isso).
    await expectLater(
      again.into(again.writtenSentences).insert(
          WrittenSentencesCompanion.insert(body: '日本語を勉強します', savedAt: writtenAt)),
      throwsA(isA<SqliteException>()),
    );
  });
}
