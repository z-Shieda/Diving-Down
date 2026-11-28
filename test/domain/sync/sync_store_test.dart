import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_merge.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_fixtures.dart';

void main() {
  late AppDatabase db;
  late SyncStore store;
  late String here;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = SyncStore(db);
    here = await db.deviceId();
  });
  tearDown(() => db.close());

  Future<MergeResult> mergeWith(SyncDocument remote, {bool firstSync = false}) async =>
      SyncMerge.merge(await store.readSnapshot(), remote, deviceId: here, firstSync: firstSync);

  /// Um pouco de cada coisa neste aparelho.
  Future<(Deck, Card)> seed() async {
    final deck = await DeckService(db).create('Japonês', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '今日', 'hoje', 'きょう');
    await ReviewService(db).record(card.id, Grade.good);
    await db.into(db.writtenKanji).insert(WrittenKanjiCompanion.insert(kanji: '日', count: 2, lastWrittenAt: DateTime(2026, 11, 20, 9)));
    await db.into(db.writtenSentences).insert(WrittenSentencesCompanion.insert(body: '水', savedAt: DateTime(2026, 11, 21, 9)));
    return (deck, card);
  }

  /// Um documento de outro aparelho que traz de tudo e mexe no cartão daqui.
  SyncDocument remoteWith(Deck deckHere, Card cardHere) => SyncDocument(
        writtenBy: 'outro',
        decks: [deck('d9', 'Kanji', by: 'outro')],
        cards: [
          card('c9', 'd9', '日', by: 'outro'),
          SyncCard(
            uuid: cardHere.uuid,
            deck: deckHere.uuid,
            front: '今日は',
            back: 'hoje (editado lá)',
            reading: 'きょうは',
            createdAt: DateTime.utc(2026, 11, 1),
            updatedAt: cardHere.updatedAt + 10,
            updatedBy: 'outro',
          ),
        ],
        reviews: [review('r9', 'c9'), review('r8', cardHere.uuid, grade: Grade.easy)],
        lessons: [lesson('l9', 'Lição do Claude', [('今日', 'きょう', 'hoje'), ('水', 'みず', 'água')], by: 'outro')],
        completedLessons: [SyncCompletedLesson(lessonKey: 'imported:l9', at: DateTime.utc(2026, 11, 22, 10))],
        writing: [SyncWriting(kanji: '日', device: 'outro', count: 1, lastAt: DateTime.utc(2026, 11, 22))],
        sentences: [SyncSentence(text: '火', savedAt: DateTime.utc(2026, 11, 22, 8))],
        studyDays: const ['2026-11-19'],
        kanaAttempts: [SyncKanaAttempt(uuid: 'k9', kana: 'あ', correct: true, at: DateTime.utc(2026, 11, 13))],
        lastLesson: const SyncLastLesson(lessonKey: 'imported:l9', at: 9999999999999),
        tombstones: [mark('frase', '水', DateTime(2026, 11, 21, 10).millisecondsSinceEpoch)],
      );

  test('MRG-06 snapshot, aplicar e ler de novo dá o documento da junção', () async {
    final (d, c) = await seed();
    final result = await mergeWith(remoteWith(d, c));

    expect(await store.apply(result), isTrue);

    expect(SyncFile.encode(await store.readSnapshot()), SyncFile.encode(result.document));
    // O item criado lá aparece aqui, e o editado lá vem inteiro.
    expect((await db.select(db.decks).get()).map((x) => x.name).toSet(), {'Japonês', 'Kanji'});
    final edited = await (db.select(db.cards)..where((x) => x.id.equals(c.id))).getSingle();
    expect((edited.front, edited.back, edited.reading), ('今日は', 'hoje (editado lá)', 'きょうは'));
    expect((await db.select(db.lessonWords).get()).map((w) => w.writing), ['今日', '水']);
    expect((await db.select(db.writtenSentences).get()).map((s) => s.body), ['火']);
    expect(await store.read('lastLesson'), 'imported:l9');
    // Aplicar de novo não muda nada.
    expect(await store.apply(SyncMerge.merge(await store.readSnapshot(), result.document, deviceId: here, firstSync: false)),
        isFalse);
  });

  test('ERR-02 falha no meio não muda o banco', () async {
    final (d, c) = await seed();
    final before = SyncFile.encode(await store.readSnapshot());
    final result = await mergeWith(remoteWith(d, c));
    for (final step in ['remaps', 'deletes', 'upserts', 'end']) {
      final failing = SyncStore(db, onStep: (s) async {
        if (s == step) throw StateError('falha forçada em $s');
      });

      await expectLater(failing.apply(result), throwsStateError);

      expect(SyncFile.encode(await store.readSnapshot()), before, reason: step);
    }
  });

  test('ERR-02 revisão gravada durante a leitura é mantida', () async {
    final (d, c) = await seed();
    final result = await mergeWith(remoteWith(d, c));
    // Depois da leitura e antes de aplicar, o usuário revisa e edita o mesmo cartão.
    await ReviewService(db).record(c.id, Grade.hard);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await CardService(db).update(c.id, '今日', 'hoje (editado aqui agora)', 'きょう');

    await store.apply(result);

    final reviews = await (db.select(db.reviews)..where((r) => r.cardId.equals(c.id))).get();
    expect(reviews.map((r) => r.grade).toSet(), {Grade.good, Grade.hard, Grade.easy});
    final card = await (db.select(db.cards)..where((x) => x.id.equals(c.id))).getSingle();
    expect(card.back, 'hoje (editado aqui agora)');
    // A mudança daqui sobe na próxima rodada.
    final next = SyncMerge.merge(await store.readSnapshot(), result.document, deviceId: here, firstSync: false);
    expect(next.document.cards.firstWhere((x) => x.uuid == c.uuid).back, 'hoje (editado aqui agora)');
  });

  test('MRG-05 deck apagado lá some aqui com cartões, revisões e a marca', () async {
    final (d, _) = await seed();
    final result = await mergeWith(SyncDocument(writtenBy: 'outro', tombstones: [mark('deck', d.uuid, 5)]));

    await store.apply(result);

    expect(await db.select(db.decks).get(), isEmpty);
    expect(await db.select(db.cards).get(), isEmpty);
    expect(await db.select(db.reviews).get(), isEmpty);
    expect((await db.select(db.tombstones).get()).map((t) => (t.entity, t.uuid, t.deletedAt)), [('deck', d.uuid, 5)]);
  });

  test('FIRST-03 trocar o uuid da lição leva a chave imported e o Continuar', () async {
    final local = await db.into(db.lessons).insertReturning(
        LessonsCompanion.insert(title: 'Lição', language: 'ja', createdAt: DateTime(2026, 11, 3)));
    await db.into(db.lessonWords).insert(
        LessonWordsCompanion.insert(lessonId: local.id, position: 0, writing: '日', kana: 'ひ', translation: 'sol'));
    await db.into(db.completedLessons).insert(
        CompletedLessonsCompanion.insert(lessonKey: 'imported:${local.uuid}', completedAt: DateTime(2026, 11, 4)));
    await store.write('lastLesson', 'imported:${local.uuid}');
    await store.write('lastLessonAt', '5');
    final deckHere = await DeckService(db).create('Japonês N5', DeckLanguage.ja);

    final result = await mergeWith(
      SyncDocument(writtenBy: 'outro', decks: [deck('rd', 'japonês n5', by: 'outro')], lessons: [lesson('rl', 'Lição', [('日', 'ひ', 'sol')])]),
      firstSync: true,
    );
    await store.apply(result);

    expect((await db.select(db.lessons).get()).map((l) => l.uuid), ['rl']);
    expect((await db.select(db.completedLessons).get()).map((c) => c.lessonKey), ['imported:rl']);
    expect(await store.read('lastLesson'), 'imported:rl');
    expect((await (db.select(db.decks)..where((x) => x.id.equals(deckHere.id))).getSingle()).uuid, 'rd');
  });
}
