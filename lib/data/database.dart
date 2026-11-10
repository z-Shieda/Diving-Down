import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Idiomas de deck aceitos (spec Q3: lista fechada).
enum DeckLanguage { ja, en, pt }

/// As quatro respostas da revisão (ANS-01).
enum Grade { again, hard, good, easy }

class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get language => textEnum<DeckLanguage>()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get newCardsPerDay => integer().withDefault(const Constant(20))();
}

class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId => integer().references(Decks, #id)();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get reading => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@TableIndex(name: 'reviews_card_id', columns: {#cardId})
class Reviews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id)();
  TextColumn get grade => textEnum<Grade>()();
  BoolColumn get isPractice => boolean().withDefault(const Constant(false))();
  DateTimeColumn get reviewedAt => dateTime()();
}

@DriftDatabase(tables: [Decks, Cards, Reviews])
class AppDatabase extends _$AppDatabase {
  /// Sem [executor], abre o banco do app no aparelho.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'diving_down'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await transaction(() => _migrateTo2(m));
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Banco da 001: acerto vira `good`, erro vira `again` (SRS-09).
  Future<void> _migrateTo2(Migrator m) async {
    await m.addColumn(decks, decks.newCardsPerDay);
    await m.alterTable(TableMigration(
      reviews,
      columnTransformer: {
        reviews.grade: const CustomExpression<String>(
            "CASE WHEN correct = 1 THEN 'good' ELSE 'again' END"),
      },
      newColumns: [reviews.grade, reviews.isPractice],
    ));
    await m.createIndex(reviewsCardId);
  }
}
