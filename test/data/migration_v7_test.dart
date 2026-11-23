import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migration_v6_test.dart' show schema5;

/// Tabelas exatas do schema 6, como a 007 as deixava.
final schema6 = [
  ...schema5,
  'CREATE TABLE IF NOT EXISTS "written_kanji" ("kanji" TEXT NOT NULL, "count" INTEGER NOT NULL, '
      '"last_written_at" INTEGER NOT NULL, PRIMARY KEY ("kanji"));',
  'CREATE TABLE IF NOT EXISTS "written_sentences" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"body" TEXT NOT NULL UNIQUE, "saved_at" INTEGER NOT NULL);',
];

final createdAt = DateTime(2026, 11, 12, 8, 15, 20);
final reviewedAt = DateTime(2026, 11, 12, 21, 40, 5);
final practicedAt = DateTime(2026, 11, 13, 7, 0, 0);
final writtenAt = DateTime(2026, 11, 22, 14, 30, 12);

int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

/// Roda o SQL da 007 num arquivo novo, sem passar pelo [AppDatabase].
class _Schema6Writer implements QueryExecutorUser {
  @override
  int get schemaVersion => 6;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    await executor.ensureOpen(this);
    for (final statement in schema6) {
      await executor.runCustom(statement);
    }
    await executor.runCustom(
        'INSERT INTO decks (id, name, language, created_at, new_cards_per_day, catalog_id) VALUES '
        "(3, 'Hiragana', 'ja', ${seconds(createdAt)}, 20, 'hiragana')");
    await executor.runCustom(
        'INSERT INTO cards (id, deck_id, front, back, reading, created_at) VALUES '
        "(40, 3, 'あ', 'a', NULL, ${seconds(createdAt)})");
    await executor.runCustom(
        'INSERT INTO reviews (id, card_id, grade, is_practice, reviewed_at) VALUES '
        "(90, 40, 'good', 0, ${seconds(reviewedAt)}), "
        "(91, 40, 'again', 1, ${seconds(practicedAt)})");
    await executor.runCustom(
        'INSERT INTO written_kanji (kanji, count, last_written_at) VALUES '
        "('日', 2, ${seconds(writtenAt)})");
    await executor.runCustom('PRAGMA user_version = 6');
  }
}

/// Cria o banco no schema 6 num arquivo real; devolve o arquivo para abrir no app atual.
Future<File> fileFrom6() async {
  final dir = await Directory.systemTemp.createTemp('diving_down_mig7');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}${Platform.pathSeparator}app.sqlite');

  final old = NativeDatabase(file);
  await old.ensureOpen(_Schema6Writer());
  await old.close();
  return file;
}

void main() {
  test('T01 migração do schema 6 mantém as revisões e cria study_days vazia', () async {
    final db = AppDatabase(NativeDatabase(await fileFrom6()));
    addTearDown(db.close);

    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.id, r.cardId, r.grade, r.isPractice, r.reviewedAt)), [
      (90, 40, Grade.good, false, reviewedAt),
      (91, 40, Grade.again, true, practicedAt),
    ]);
    final kanji = await db.select(db.writtenKanji).get();
    expect(kanji.map((k) => (k.kanji, k.count, k.lastWrittenAt)), [('日', 2, writtenAt)]);

    expect(await db.select(db.studyDays).get(), isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 7);
  });

  test('T01 banco novo já tem study_days', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await db.select(db.studyDays).get(), isEmpty);
  });

  test('T01 o mesmo dia gravado duas vezes fica numa linha só', () async {
    final db = AppDatabase(NativeDatabase(await fileFrom6()));
    addTearDown(db.close);
    final day = DateTime(2026, 11, 23);

    for (var i = 0; i < 2; i++) {
      await db.into(db.studyDays).insert(StudyDaysCompanion.insert(day: day), mode: InsertMode.insertOrIgnore);
    }

    final rows = await db.select(db.studyDays).get();
    expect(rows.map((r) => r.day), [day]);
  });
}
