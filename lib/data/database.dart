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

  /// Item do catálogo de onde o deck veio (005); nulo nos outros decks.
  TextColumn get catalogId => text().nullable()();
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

/// Lição importada (LES-02). As do pacote vêm do asset, não do banco.
@DataClassName('ImportedLesson')
class Lessons extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get language => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Palavra de uma lição importada, na ordem de [position].
@DataClassName('ImportedLessonWord')
class LessonWords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lessonId => integer().references(Lessons, #id)();
  IntColumn get position => integer()();
  TextColumn get writing => text()();
  TextColumn get kana => text()();
  TextColumn get translation => text()();
  TextColumn get example => text().nullable()();
  TextColumn get exampleTranslation => text().nullable()();
}

/// Lição concluída (LES-03): `pack:<n>` ou `imported:<id>`.
@DataClassName('CompletedLesson')
class CompletedLessons extends Table {
  TextColumn get lessonKey => text()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {lessonKey};
}

/// Resposta do quiz de kana (QUIZ-07). Não é revisão de deck (QUIZ-10).
class KanaQuizAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kana => text()();
  BoolColumn get correct => boolean()();
  DateTimeColumn get answeredAt => dateTime()();
}

/// Kanji escrito no quadro (HIST-01): quantas vezes a usuária tocou um candidato com ele e quando foi
/// a última. Não sai na exportação de decks: vai com a sincronização (004).
@DataClassName('WrittenKanjiRow')
class WrittenKanji extends Table {
  TextColumn get kanji => text()();
  IntColumn get count => integer()();
  DateTimeColumn get lastWrittenAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {kanji};
}

/// Frase montada no quadro (FRASE-10); o mesmo texto não se repete.
@DataClassName('WrittenSentence')
class WrittenSentences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get body => text().unique()();
  DateTimeColumn get savedAt => dateTime()();
}

/// Dia local estudado (SEQ-01), gravado pelas atividades que não deixam outra data por dia:
/// fala, ouvir e escrita. [day] é a meia-noite local.
@DataClassName('StudyDayRow')
class StudyDays extends Table {
  DateTimeColumn get day => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

@DriftDatabase(tables: [
  Decks,
  Cards,
  Reviews,
  Lessons,
  LessonWords,
  CompletedLessons,
  KanaQuizAttempts,
  WrittenKanji,
  WrittenSentences,
  StudyDays,
])
class AppDatabase extends _$AppDatabase {
  /// Sem [executor], abre o banco do app no aparelho.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'diving_down'));

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await transaction(() => _migrateTo2(m));
          if (from < 3) await transaction(() => _migrateTo3(m));
          if (from < 4) await transaction(() => _migrateTo4(m));
          if (from < 5) await transaction(() => _migrateTo5(m));
          if (from < 6) await transaction(() => _migrateTo6(m));
          if (from < 7) await transaction(() => _migrateTo7(m));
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

  /// 003: só cria as tabelas de lições; os dados da 002 ficam como estão.
  Future<void> _migrateTo3(Migrator m) async {
    await m.createTable(lessons);
    await m.createTable(lessonWords);
    await m.createTable(completedLessons);
  }

  /// 005: só a coluna de origem do catálogo; os decks antigos ficam com nulo.
  Future<void> _migrateTo4(Migrator m) async {
    await m.addColumn(decks, decks.catalogId);
  }

  /// 008: só a tabela de respostas do quiz de kana; o resto fica como está.
  Future<void> _migrateTo5(Migrator m) async {
    await m.createTable(kanaQuizAttempts);
  }

  /// 007: só as tabelas do histórico da escrita; o resto fica como está.
  Future<void> _migrateTo6(Migrator m) async {
    await m.createTable(writtenKanji);
    await m.createTable(writtenSentences);
  }

  /// 012: só a tabela de dias estudados; o resto fica como está.
  Future<void> _migrateTo7(Migrator m) async {
    await m.createTable(studyDays);
  }
}
