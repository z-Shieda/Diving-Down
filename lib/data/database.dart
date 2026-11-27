import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

part 'database.g.dart';

/// UUID v4 novo: identidade de um item entre aparelhos (004, AD-016).
String newUuid() => const Uuid().v4();

/// UUID v5 fixo de [name] (ex.: `dd:catalogo:hiragana`): dois aparelhos que criam o mesmo
/// item chegam ao mesmo `uuid` sem conversar.
String stableUuid(String name) => const Uuid().v5(Namespace.url.value, name);

/// Agora em ms UTC, a unidade de `updatedAt` (o drift grava datas em segundos).
int nowMs() => DateTime.now().millisecondsSinceEpoch;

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

  /// Identidade entre aparelhos (004).
  TextColumn get uuid => text().unique().clientDefault(newUuid)();

  /// Última criação ou edição, em ms UTC (004).
  IntColumn get updatedAt => integer().clientDefault(nowMs)();

  /// Id do aparelho da última criação ou edição (`SyncState.deviceId`).
  TextColumn get updatedBy => text().withDefault(const Constant(''))();
}

class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId => integer().references(Decks, #id)();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get reading => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// Identidade entre aparelhos (004).
  TextColumn get uuid => text().unique().clientDefault(newUuid)();

  /// Última criação ou edição, em ms UTC (004).
  IntColumn get updatedAt => integer().clientDefault(nowMs)();

  /// Id do aparelho da última criação ou edição (`SyncState.deviceId`).
  TextColumn get updatedBy => text().withDefault(const Constant(''))();
}

@TableIndex(name: 'reviews_card_id', columns: {#cardId})
class Reviews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id)();
  TextColumn get grade => textEnum<Grade>()();
  BoolColumn get isPractice => boolean().withDefault(const Constant(false))();
  DateTimeColumn get reviewedAt => dateTime()();

  /// Identidade entre aparelhos (004).
  TextColumn get uuid => text().unique().clientDefault(newUuid)();
}

/// Lição importada (LES-02). As do pacote vêm do asset, não do banco.
@DataClassName('ImportedLesson')
class Lessons extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get language => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// Identidade entre aparelhos (004).
  TextColumn get uuid => text().unique().clientDefault(newUuid)();

  /// Última criação ou edição, em ms UTC (004).
  IntColumn get updatedAt => integer().clientDefault(nowMs)();

  /// Id do aparelho da última criação ou edição (`SyncState.deviceId`).
  TextColumn get updatedBy => text().withDefault(const Constant(''))();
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

/// Lição concluída (LES-03): `pack:<n>` ou `imported:<uuid>` (até o schema 7, `imported:<id>`).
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

  /// Identidade entre aparelhos (004).
  TextColumn get uuid => text().unique().clientDefault(newUuid)();
}

/// Kanji escrito no quadro (HIST-01): quantas vezes o usuário tocou um candidato com ele e quando foi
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

  /// Identidade entre aparelhos (004).
  TextColumn get uuid => text().unique().clientDefault(newUuid)();
}

/// Dia local estudado (SEQ-01), gravado pelas atividades que não deixam outra data por dia:
/// fala, ouvir e escrita. [day] é a meia-noite local.
@DataClassName('StudyDayRow')
class StudyDays extends Table {
  DateTimeColumn get day => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

/// Escrita dos outros aparelhos, vinda da nuvem (DATA-01): [WrittenKanji] continua sendo só
/// a deste aparelho.
@DataClassName('OtherWrittenKanjiRow')
class OtherWrittenKanji extends Table {
  TextColumn get kanji => text()();
  TextColumn get deviceId => text()();
  IntColumn get count => integer()();
  DateTimeColumn get lastWrittenAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {kanji, deviceId};
}

/// Marca de item apagado (MRG-04, MRG-05): [entity] é `deck`, `card` ou `frase`; a Frase usa
/// o texto como [uuid].
@DataClassName('Tombstone')
class Tombstones extends Table {
  TextColumn get entity => text()();
  TextColumn get uuid => text()();

  /// Em ms UTC.
  IntColumn get deletedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {entity, uuid};
}

/// Estado da sincronização, chave e valor: `deviceId`, `lastLesson`, `lastLessonAt`, …
@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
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
  OtherWrittenKanji,
  Tombstones,
  SyncState,
])
class AppDatabase extends _$AppDatabase {
  /// Sem [executor], abre o banco do app no aparelho.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'diving_down'));

  @override
  int get schemaVersion => 8;

  /// [preferred] (um UUID v5 fixo) se nenhum deck ou cartão o usa e ele não tem marca de
  /// apagado; senão um v4 novo. Reusar o uuid de um item apagado faria a junção apagá-lo de novo.
  Future<String> unusedUuid(String preferred, {required String entity}) async {
    final (TableInfo table, GeneratedColumn<String> column) =
        entity == 'deck' ? (decks, decks.uuid) : (cards, cards.uuid);
    final taken = await (selectOnly(table)
          ..addColumns([column])
          ..where(column.equals(preferred)))
        .getSingleOrNull();
    final marked = await (select(tombstones)
          ..where((t) => t.entity.equals(entity) & t.uuid.equals(preferred)))
        .getSingleOrNull();
    return taken == null && marked == null ? preferred : newUuid();
  }

  /// Grava a marca de apagado de [entity]/[uuid] (MRG-04); a mais antiga fica.
  Future<void> markDeleted(String entity, String uuid, {int? at}) =>
      into(tombstones).insert(
        TombstonesCompanion.insert(entity: entity, uuid: uuid, deletedAt: at ?? nowMs()),
        mode: InsertMode.insertOrIgnore,
      );

  /// Id deste aparelho (UUID v4), criado em [SyncState] na primeira vez que é pedido.
  Future<String> deviceId() => transaction(() async {
        final row = await (select(syncState)..where((s) => s.key.equals('deviceId'))).getSingleOrNull();
        if (row != null) return row.value;
        final id = newUuid();
        await into(syncState).insert(SyncStateCompanion.insert(key: 'deviceId', value: id));
        return id;
      });

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await transaction(() => _migrateTo2(m));
          if (from < 3) await transaction(() => _migrateTo3(m));
          if (from < 4) await transaction(() => _migrateTo4(m));
          if (from < 5) await transaction(() => _migrateTo5(m));
          if (from < 6) await transaction(() => _migrateTo6(m));
          if (from < 7) await transaction(() => _migrateTo7(m));
          if (from < 8) await transaction(() => _migrateTo8(m));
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
        // A tabela nasce com o schema atual: o uuid da 004 precisa de valor já aqui.
        reviews.uuid: _sqlUuidV4,
      },
      newColumns: [reviews.grade, reviews.isPractice, reviews.uuid],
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

  /// UUID v4 por linha, em SQL (randomblob é sorteado a cada linha).
  static const _sqlUuidV4 = CustomExpression<String>(
      "lower(hex(randomblob(4))) || '-' || lower(hex(randomblob(2))) || '-4' || "
      "substr(lower(hex(randomblob(2))), 2) || '-' || "
      "substr('89ab', 1 + (abs(random()) % 4), 1) || substr(lower(hex(randomblob(2))), 2) || '-' || "
      'lower(hex(randomblob(6)))');

  /// 004: `uuid` em cada linha sincronizável, `updatedAt`/`updatedBy` em decks, cartões e
  /// lições, chaves `imported:<uuid>`, UUID v5 nos decks do catálogo e as tabelas novas.
  Future<void> _migrateTo8(Migrator m) async {
    const updatedAt = CustomExpression<int>('created_at * 1000');
    const updatedBy = CustomExpression<String>("'migracao'");
    for (final (table, stamped) in <(TableInfo, bool)>[
      (decks, true),
      (cards, true),
      (reviews, false),
      (lessons, true),
      (kanaQuizAttempts, false),
      (writtenSentences, false),
    ]) {
      final columns = {for (final c in table.$columns) c.$name: c};
      await m.alterTable(TableMigration(
        table,
        columnTransformer: {
          columns['uuid']!: _sqlUuidV4,
          if (stamped) columns['updated_at']!: updatedAt,
          if (stamped) columns['updated_by']!: updatedBy,
        },
        newColumns: [
          columns['uuid']!,
          if (stamped) columns['updated_at']!,
          if (stamped) columns['updated_by']!,
        ],
      ));
    }
    // O alterTable recria o índice reviews_card_id junto com a tabela.
    await customStatement(
        "UPDATE completed_lessons SET lesson_key = 'imported:' || "
        "(SELECT uuid FROM lessons WHERE 'imported:' || lessons.id = completed_lessons.lesson_key) "
        "WHERE lesson_key IN (SELECT 'imported:' || id FROM lessons)");
    // Decks do catálogo: o mesmo catalogId é o mesmo deck em qualquer aparelho. Se houver dois
    // (o app não deixa), só o primeiro recebe o v5, para o uuid continuar único.
    final seen = <String>{};
    final rows = await customSelect(
            'SELECT id, catalog_id FROM decks WHERE catalog_id IS NOT NULL ORDER BY id')
        .get();
    for (final row in rows) {
      final catalogId = row.read<String>('catalog_id');
      if (!seen.add(catalogId)) continue;
      await customUpdate('UPDATE decks SET uuid = ? WHERE id = ?',
          variables: [
            Variable.withString(stableUuid('dd:catalogo:$catalogId')),
            Variable.withInt(row.read<int>('id')),
          ],
          updates: {decks});
    }
    // SPEC_DEVIATION: o design pede que a migração copie a última lição das preferências.
    // Reason: a migração do drift não alcança o SharedPreferences; o LastLessonStore copia o
    // valor na primeira leitura (T06).
    await m.createTable(otherWrittenKanji);
    await m.createTable(tombstones);
    await m.createTable(syncState);
  }
}
