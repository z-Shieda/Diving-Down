import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/lessons/exercise_session.dart';
import 'package:diving_down/domain/lessons/lesson_completion_service.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const lessonWords = [
  LessonWord(writing: '今日', kana: 'きょう', translation: 'hoje'),
  LessonWord(writing: '水', kana: 'みず', translation: 'água'),
  LessonWord(writing: 'ありがとう', kana: 'ありがとう', translation: 'obrigado'),
  LessonWord(writing: '先生', kana: 'せんせい', translation: 'professor'),
];

/// Responde o exercício: as palavras de [wrong] (pela escrita) erradas, as outras certas.
ExerciseSession finished(List<LessonWord> words, {Set<String> wrong = const {}}) {
  final session = ExerciseSession(words, random: Random(3));
  while (!session.finished) {
    final q = session.current!;
    session.answer(wrong.contains(q.word.writing) ? q.options.firstWhere((o) => o != q.correctOption) : q.correctOption);
  }
  return session;
}

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 11, 11, 10, 30);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  LessonCompletionService service() => LessonCompletionService(db, now: () => now);

  Future<List<Deck>> decks() => db.select(db.decks).get();
  Future<List<Card>> cards() => (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
  Future<List<Review>> reviewsOf(int cardId) => (db.select(db.reviews)..where((r) => r.cardId.equals(cardId))).get();

  test('SRS-11 concluir cria os cartões', () async {
    await service().complete('pack:1', finished(lessonWords));

    final deck = (await decks()).single;
    expect(deck.name, 'Lições de japonês');
    final rows = await cards();
    expect(rows, hasLength(4));
    expect(rows.every((c) => c.deckId == deck.id), isTrue);
    final byFront = {for (final c in rows) c.front: c};
    expect(byFront.keys.toSet(), {'今日', '水', 'ありがとう', '先生'});
    for (final w in lessonWords) {
      expect(byFront[w.writing]!.back, w.translation);
      expect(byFront[w.writing]!.reading, w.kana);
    }
    // A lição fica marcada como concluída (EXE-05).
    final done = await db.select(db.completedLessons).get();
    expect(done.single.lessonKey, 'pack:1');
    expect(done.single.completedAt, now);
  });

  test('SRS-12 respostas do exercício viram revisões', () async {
    await service().complete('pack:1', finished(lessonWords, wrong: {'水'}));

    for (final card in await cards()) {
      final reviews = await reviewsOf(card.id);
      expect(reviews, hasLength(1));
      expect(reviews.single.reviewedAt, now);
      expect(reviews.single.isPractice, isFalse);
      final schedule = Scheduler.fromHistory(reviews);
      if (card.front == '水') {
        expect(reviews.single.grade, Grade.again);
        expect(schedule.nextDate, DateTime(2026, 11, 12));
      } else {
        expect(reviews.single.grade, Grade.good);
        expect(schedule.nextDate, DateTime(2026, 11, 13));
      }
    }
  });

  test('SRS-13 cria o deck de lições', () async {
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);

    await service().complete('pack:1', finished(lessonWords));

    final created = (await decks()).where((d) => d.name == 'Lições de japonês').toList();
    expect(created, hasLength(1));
    expect(created.single.language, DeckLanguage.ja);
  });

  test('SRS-13 usa o deck de lições que já existe', () async {
    final existing = await DeckService(db).create('Lições de japonês', DeckLanguage.ja);
    await CardService(db).add(existing.id, '猫', 'gato', 'ねこ');

    await service().complete('pack:1', finished(lessonWords));

    expect((await decks()).map((d) => d.id), [existing.id]);
    expect(await cards(), hasLength(5));
  });

  test('SRS-14 palavra repetida usa o cartão existente', () async {
    await service().complete('pack:1', finished(lessonWords));
    final before = await cards();
    final water = before.firstWhere((c) => c.front == '水');

    const second = [
      LessonWord(writing: '水', kana: 'みず', translation: 'água (bebida)'),
      LessonWord(writing: '猫', kana: 'ねこ', translation: 'gato'),
    ];
    await LessonCompletionService(db, now: () => DateTime(2026, 11, 12, 9))
        .complete('imported:1', finished(second, wrong: {'水'}));

    final after = await cards();
    expect(after, hasLength(5));
    expect(after.where((c) => c.front == '水').map((c) => c.id), [water.id]);
    final reviews = await reviewsOf(water.id);
    expect(reviews.map((r) => r.grade), [Grade.good, Grade.again]);
    expect(after.where((c) => c.front == '猫'), hasLength(1));
  });

  test('SRS-15 sair no meio não cria nada', () async {
    final session = ExerciseSession(lessonWords, random: Random(3));
    session.answer(session.current!.correctOption);

    await expectLater(service().complete('pack:1', session), throwsStateError);

    expect(await decks(), isEmpty);
    expect(await cards(), isEmpty);
    expect(await db.select(db.reviews).get(), isEmpty);
    expect(await db.select(db.completedLessons).get(), isEmpty);
  });
}
