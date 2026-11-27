import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/lessons/exercise_session.dart';
import 'package:diving_down/domain/lessons/lesson_completion_service.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_import_service.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

const words = [
  LessonWord(writing: '今日', kana: 'きょう', translation: 'hoje'),
  LessonWord(writing: '水', kana: 'みず', translation: 'água'),
  LessonWord(writing: '先生', kana: 'せんせい', translation: 'professor'),
];

const hiragana = CatalogDeck(id: 'hiragana', kind: CatalogDeckKind.kana, kana: ['あ', 'い', 'う']);

ExerciseSession finished(List<LessonWord> words) {
  final session = ExerciseSession(words, random: Random(3));
  while (!session.finished) {
    session.answer(session.current!.correctOption);
  }
  return session;
}

/// UUID v5 pelo nome, como o design define (namespace URL do pacote uuid).
String v5(String name) => const Uuid().v5(Namespace.url.value, name);

AppDatabase openDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

Future<List<Card>> cardsOf(AppDatabase db) =>
    (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();

void main() {
  test('MRG-06 dois aparelhos concluem a mesma lição e geram o mesmo deck e cartões', () async {
    final a = openDb();
    final b = openDb();
    // Em b o deck já tem outro cartão antes: o id local muda, o uuid não.
    await LessonCompletionService(a, now: () => DateTime(2026, 11, 20)).complete('pack:1', finished(words));
    await LessonCompletionService(b, now: () => DateTime(2026, 11, 21))
        .complete('pack:2', finished(const [LessonWord(writing: '猫', kana: 'ねこ', translation: 'gato')]));
    await LessonCompletionService(b, now: () => DateTime(2026, 11, 22)).complete('pack:1', finished(words));

    final deckA = (await a.select(a.decks).get()).single;
    final deckB = (await b.select(b.decks).get()).single;
    expect(deckA.uuid, v5('dd:licoes:ja'));
    expect(deckB.uuid, deckA.uuid);

    final cardsA = {for (final c in await cardsOf(a)) c.front: c.uuid};
    final cardsB = {for (final c in await cardsOf(b)) c.front: c.uuid};
    expect(cardsA, {
      '今日': v5('${deckA.uuid}|今日|きょう'),
      '水': v5('${deckA.uuid}|水|みず'),
      '先生': v5('${deckA.uuid}|先生|せんせい'),
    });
    for (final front in cardsA.keys) {
      expect(cardsB[front], cardsA[front]);
    }
    expect(cardsB['猫'], v5('${deckA.uuid}|猫|ねこ'));
  });

  test('MRG-06 cartão de lição editado não faz a palavra repetida colidir no uuid', () async {
    final db = openDb();
    await LessonCompletionService(db).complete('pack:1', finished(words));
    final water = (await cardsOf(db)).firstWhere((c) => c.front == '水');
    await (db.update(db.cards)..where((c) => c.id.equals(water.id))).write(const CardsCompanion(front: Value('お水')));

    await LessonCompletionService(db).complete('pack:2', finished(const [LessonWord(writing: '水', kana: 'みず', translation: 'água')]));

    final again = (await cardsOf(db)).where((c) => c.front == '水').single;
    expect(again.uuid, isNot(water.uuid));
    expect(again.id, isNot(water.id));
  });

  test('MRG-06 deck de lição apagado não volta com o uuid da marca', () async {
    final db = openDb();
    await LessonCompletionService(db).complete('pack:1', finished(words));
    final deck = (await db.select(db.decks).get()).single;
    await DeckService(db).delete(deck.id);
    await db.into(db.tombstones).insertOnConflictUpdate(
        TombstonesCompanion.insert(entity: 'deck', uuid: deck.uuid, deletedAt: 1));

    await LessonCompletionService(db).complete('pack:2', finished(words));

    final recreated = (await db.select(db.decks).get()).single;
    expect(recreated.name, LessonCompletionService.deckName);
    expect(recreated.uuid, isNot(deck.uuid));
  });

  test('MRG-06 o mesmo deck do catálogo em dois aparelhos tem o mesmo uuid', () async {
    final a = openDb();
    final b = openDb();
    await DeckService(b).create('Outro', DeckLanguage.ja);

    final deckA = await CatalogService(a, now: () => DateTime(2026, 11, 20)).add(hiragana, 'Hiragana');
    final deckB = await CatalogService(b, now: () => DateTime(2026, 11, 25)).add(hiragana, 'Meu hiragana');

    expect(deckA.uuid, v5('dd:catalogo:hiragana'));
    expect(deckB.uuid, deckA.uuid);
    final cardsA = [for (final c in await cardsOf(a)) c.uuid];
    final cardsB = [for (final c in await cardsOf(b)) c.uuid];
    expect(cardsA, hasLength(3));
    expect(cardsB, cardsA);
    expect(cardsA.toSet(), hasLength(3));
  });

  test('MRG-07 lição importada tem chave imported:<uuid> e carimbo de alteração', () async {
    final db = openDb();
    const pack = LessonPack(lessons: [], sources: []);
    final before = DateTime.now().millisecondsSinceEpoch;

    final result = await LessonImportService(db, pack).importLesson(
        '{"tipo": "licao", "versao_formato": 1, "titulo": "Do PDF", "idioma": "ja", '
        '"palavras": [{"escrita": "駅", "kana": "えき", "traducao": "estação"}]}');
    expect(result.title, 'Do PDF');

    final lesson = (await db.select(db.lessons).get()).single;
    expect(result.key, 'imported:${lesson.uuid}');
    expect(lesson.uuid, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(lesson.updatedAt, inInclusiveRange(before, DateTime.now().millisecondsSinceEpoch));
    expect(lesson.updatedBy, await db.deviceId());

    final repo = LessonRepository(db, pack);
    expect((await repo.list()).single.key, result.key);
    expect((await repo.load(result.key)).title, 'Do PDF');
  });
}
