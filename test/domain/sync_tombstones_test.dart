import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/kana/kana_quiz.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final v4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<List<(String, String)>> marks() async =>
      [for (final t in await db.select(db.tombstones).get()) (t.entity, t.uuid)];

  Matcher since(int before) => inInclusiveRange(before, DateTime.now().millisecondsSinceEpoch);

  WritingHistoryService history() => WritingHistoryService(db, KanjiDictionary.parse('{"kanji": {}}'));

  test('MRG-05 apagar deck grava a marca do deck na mesma transação', () async {
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '今日', 'hoje', 'きょう');
    await ReviewService(db).record(card.id, Grade.good);
    final before = DateTime.now().millisecondsSinceEpoch;

    await DeckService(db).delete(deck.id);

    expect(await marks(), [('deck', deck.uuid)]);
    expect((await db.select(db.tombstones).get()).single.deletedAt, since(before));
    expect(await db.select(db.decks).get(), isEmpty);
    expect(await db.select(db.cards).get(), isEmpty);
    expect(await db.select(db.reviews).get(), isEmpty);
  });

  test('MRG-04 apagar cartão grava a marca do cartão e mantém o deck', () async {
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '今日', 'hoje', 'きょう');
    final other = await CardService(db).add(deck.id, '水', 'água', 'みず');
    final before = DateTime.now().millisecondsSinceEpoch;

    await CardService(db).delete(card.id);

    expect(await marks(), [('card', card.uuid)]);
    expect((await db.select(db.tombstones).get()).single.deletedAt, since(before));
    expect((await db.select(db.cards).get()).map((c) => c.uuid), [other.uuid]);
  });

  test('MRG-05 apagar deck que falha no meio não deixa marca', () async {
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    // O último passo (apagar o deck) falha: a marca gravada antes volta junto.
    final card = await CardService(db).add(deck.id, '今日', 'hoje', 'きょう');
    await db.customStatement('CREATE TRIGGER falha BEFORE DELETE ON decks BEGIN SELECT RAISE(ABORT, "x"); END');

    await expectLater(DeckService(db).delete(deck.id), throwsA(anything));

    expect(await marks(), isEmpty);
    expect((await db.select(db.cards).get()).map((c) => c.id), [card.id]);
  });

  test('DATA-02 apagar Frase grava a marca com o texto', () async {
    final at = DateTime(2026, 11, 21, 9);
    await history().saveSentence('今日はいい天気', DateTime(2026, 11, 20));
    await history().saveSentence('水をください', DateTime(2026, 11, 20));

    await history().deleteSentence('今日はいい天気', at);

    expect((await history().sentences()).map((s) => s.body), ['水をください']);
    final mark = (await db.select(db.tombstones).get()).single;
    expect((mark.entity, mark.uuid, mark.deletedAt), ('frase', '今日はいい天気', at.millisecondsSinceEpoch));
  });

  test('DATA-02 Frase salva de novo e apagada de novo fica com a marca da última vez', () async {
    final later = DateTime(2026, 11, 23, 9);
    await history().saveSentence('今日はいい天気', DateTime(2026, 11, 20));
    await history().deleteSentence('今日はいい天気', DateTime(2026, 11, 21));
    await history().saveSentence('今日はいい天気', DateTime(2026, 11, 22));

    await history().deleteSentence('今日はいい天気', later);

    final mark = (await db.select(db.tombstones).get()).single;
    expect(mark.deletedAt, later.millisecondsSinceEpoch);
    expect(await history().sentences(), isEmpty);
  });

  test('MRG-05 revisão num cartão apagado não lança e não grava', () async {
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '今日', 'hoje', 'きょう');
    await CardService(db).delete(card.id);

    await ReviewService(db).record(card.id, Grade.good);
    await ReviewService(db).record(card.id, Grade.again, practice: true);

    expect(await db.select(db.reviews).get(), isEmpty);
  });

  test('MRG-01 revisão de cartão existente continua gravada com uuid', () async {
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(db).add(deck.id, '今日', 'hoje', 'きょう');

    await ReviewService(db, now: () => DateTime(2026, 11, 20, 8)).record(card.id, Grade.good);
    await ReviewService(db, now: () => DateTime(2026, 11, 20, 9)).record(card.id, Grade.hard);

    final reviews = await (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();
    expect(reviews.map((r) => (r.cardId, r.grade, r.reviewedAt)), [
      (card.id, Grade.good, DateTime(2026, 11, 20, 8)),
      (card.id, Grade.hard, DateTime(2026, 11, 20, 9)),
    ]);
    for (final r in reviews) {
      expect(r.uuid, matches(v4));
    }
    expect(reviews[0].uuid, isNot(reviews[1].uuid));
  });

  test('DATA-04 cada resposta do quiz de kana recebe um uuid próprio', () async {
    await KanaQuizService(db).record('あ', true);
    await KanaQuizService(db).record('あ', true);

    final attempts = await db.select(db.kanaQuizAttempts).get();
    expect(attempts, hasLength(2));
    for (final a in attempts) {
      expect(a.uuid, matches(v4));
    }
    expect(attempts[0].uuid, isNot(attempts[1].uuid));
  });

  test('DATA-02 cada Frase recebe um uuid e salvar de novo o mesmo texto não o troca', () async {
    await history().saveSentence('今日はいい天気', DateTime(2026, 11, 20));
    final first = (await history().sentences()).single;
    await history().saveSentence('今日はいい天気', DateTime(2026, 11, 22));

    final again = (await history().sentences()).single;
    expect(first.uuid, matches(v4));
    expect(again.uuid, first.uuid);
    expect(again.savedAt, DateTime(2026, 11, 22));
  });
}
