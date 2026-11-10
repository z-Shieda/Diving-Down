import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Idiomas de deck aceitos (spec Q3: lista fechada).
enum DeckLanguage { ja, en, pt }

class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get language => textEnum<DeckLanguage>()();
  DateTimeColumn get createdAt => dateTime()();
}

class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId => integer().references(Decks, #id)();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get reading => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class Reviews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id)();
  BoolColumn get correct => boolean()();
  DateTimeColumn get reviewedAt => dateTime()();
}

@DriftDatabase(tables: [Decks, Cards, Reviews])
class AppDatabase extends _$AppDatabase {
  /// Sem [executor], abre o banco do app no aparelho.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'diving_down'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
