import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late int cardId;

  final now = DateTime(2026, 11, 23, 15);
  StudyDays service() => StudyDays(db, now: () => now);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final deckId = await db.into(db.decks).insert(DecksCompanion.insert(
          name: 'Deck',
          language: DeckLanguage.ja,
          createdAt: DateTime(2026, 10, 1),
        ));
    cardId = await db.into(db.cards).insert(CardsCompanion.insert(
          deckId: deckId,
          front: '水',
          back: 'água',
          createdAt: DateTime(2026, 10, 1),
        ));
  });

  Future<void> review(DateTime at, {bool practice = false}) => db.into(db.reviews).insert(ReviewsCompanion.insert(
        cardId: cardId,
        grade: Grade.good,
        isPractice: Value(practice),
        reviewedAt: at,
      ));
  Future<void> lesson(String key, DateTime at) =>
      db.into(db.completedLessons).insert(CompletedLessonsCompanion.insert(lessonKey: key, completedAt: at));
  Future<void> kana(DateTime at) =>
      db.into(db.kanaQuizAttempts).insert(KanaQuizAttemptsCompanion.insert(kana: 'あ', correct: true, answeredAt: at));
  Future<void> kanji(String k, DateTime at) =>
      db.into(db.writtenKanji).insert(WrittenKanjiCompanion.insert(kanji: k, count: 1, lastWrittenAt: at));
  Future<void> sentence(String body, DateTime at) =>
      db.into(db.writtenSentences).insert(WrittenSentencesCompanion.insert(body: body, savedAt: at));

  test('SEQ-01 cada fonte conta o dia uma vez', () async {
    expect(await service().days(), isEmpty);

    // Cada fonte sozinha, num dia só dela, faz esse dia contar.
    await review(DateTime(2026, 11, 1, 9)); // revisão da agenda
    await review(DateTime(2026, 11, 2, 9), practice: true); // treino
    await lesson('pack:1', DateTime(2026, 11, 3, 9)); // lição concluída
    await kana(DateTime(2026, 11, 4, 9)); // quiz de kana
    await kanji('日', DateTime(2026, 11, 5, 9)); // kanji escolhido no quadro
    await sentence('日本語', DateTime(2026, 11, 6, 9)); // frase salva
    await service().mark(DateTime(2026, 11, 7, 9)); // ouvir / fala gravam em study_days

    expect(await service().days(), {
      for (var d = 1; d <= 7; d++) DateTime(2026, 11, d),
    });

    // Todas as fontes no mesmo dia, várias vezes, dão um dia só.
    final busy = DateTime(2026, 11, 10);
    await review(busy.add(const Duration(hours: 8)));
    await review(busy.add(const Duration(hours: 9)), practice: true);
    await lesson('pack:2', busy.add(const Duration(hours: 10)));
    await kana(busy.add(const Duration(hours: 11)));
    await kana(busy.add(const Duration(hours: 11, minutes: 5)));
    await kanji('本', busy.add(const Duration(hours: 12)));
    await sentence('本です', busy.add(const Duration(hours: 13)));
    await service().mark(busy.add(const Duration(hours: 14)));
    await service().mark(busy.add(const Duration(hours: 20)));

    final days = await service().days();
    expect(days.where((d) => d == busy), hasLength(1));
    expect(days, hasLength(8));
    expect((await db.select(db.studyDays).get()).map((r) => r.day).toSet(), {DateTime(2026, 11, 7), busy});
  });

  test('T02 23:59 e 00:01 locais caem em dias diferentes', () async {
    await review(DateTime(2026, 11, 20, 23, 59));
    await service().mark(DateTime(2026, 11, 21, 0, 1));
    await kana(DateTime(2026, 11, 30, 23, 59)); // virada de mês
    await lesson('pack:3', DateTime(2026, 12, 1, 0, 1));

    expect(await service().days(), {
      DateTime(2026, 11, 20),
      DateTime(2026, 11, 21),
      DateTime(2026, 11, 30),
      DateTime(2026, 12, 1),
    });
  });

  test('T02 dia de hoje estudado ou não', () async {
    await review(DateTime(2026, 11, 22, 23, 59)); // ontem
    expect(await service().studiedToday(), isFalse);

    await service().mark(DateTime(2026, 11, 23, 0, 1));
    expect(await service().studiedToday(), isTrue);
  });
}
