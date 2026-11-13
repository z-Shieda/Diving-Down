import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/domain/kana/kana_progress.dart';
import 'package:diving_down/domain/kana/kana_status.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const n = KanaStatus.newKana, l = KanaStatus.learning, d = KanaStatus.learned;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late Catalog catalog;
  late KanaChart hiragana;
  late KanaChart katakana;
  late KanaProgressService service;

  setUpAll(() async {
    catalog = Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));
    CatalogDeck deck(KanaScript s) => catalog.decks.singleWhere((d) => d.id == s.catalogId);
    hiragana = KanaChart.build(KanaScript.hiragana, deck(KanaScript.hiragana));
    katakana = KanaChart.build(KanaScript.katakana, deck(KanaScript.katakana));
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = KanaProgressService(db);
  });
  tearDown(() => db.close());

  Future<Deck> addDeck(String id, String name) =>
      CatalogService(db).add(catalog.decks.singleWhere((d) => d.id == id), name);

  Future<int> cardOf(int deckId, String front) async =>
      (await (db.select(db.cards)..where((c) => c.deckId.equals(deckId) & c.front.equals(front))).getSingle()).id;

  /// Revisões que contam, uma por dia a partir de 1/11/2026.
  Future<void> review(int cardId, List<Grade> grades) async {
    for (var i = 0; i < grades.length; i++) {
      await db.into(db.reviews).insert(
          ReviewsCompanion.insert(cardId: cardId, grade: grades[i], reviewedAt: DateTime(2026, 11, 1 + i, 9)));
    }
  }

  /// Acertos do quiz, um por dia a partir de 1/11/2026.
  Future<void> quizHits(String kana, int days) async {
    for (var i = 0; i < days; i++) {
      await db.into(db.kanaQuizAttempts).insert(
          KanaQuizAttemptsCompanion.insert(kana: kana, correct: true, answeredAt: DateTime(2026, 11, 1 + i, 9)));
    }
  }

  (int, int, int) counts(KanaCounts c) => (c.learned, c.learning, c.total);

  test('STATE-08 cartão associado pela frente no deck do catálogo', () async {
    final deck = await addDeck('hiragana', 'Hiragana');
    await review(await cardOf(deck.id, 'あ'), [Grade.good, Grade.easy]);
    await review(await cardOf(deck.id, 'し'), [Grade.good]);

    final progress = await service.load(hiragana);
    expect(progress.deck?.id, deck.id);
    expect(progress.statusOf('あ', KanaSource.review), d);
    expect(progress.statusOf('し', KanaSource.review), l);
    expect(progress.statusOf('い', KanaSource.review), n);

    final kata = await service.load(katakana);
    expect(kata.deck, isNull);
    expect(kata.statusOf('ア', KanaSource.review), n);
  });

  test('STATE-08 deck de outro catalogId ou sem catalogId é ignorado', () async {
    for (final catalogId in [null, 'kanji-basicos']) {
      final deckId = await db.into(db.decks).insert(DecksCompanion.insert(
          name: 'Meu deck $catalogId',
          language: DeckLanguage.ja,
          createdAt: DateTime(2026, 11, 1),
          catalogId: Value(catalogId)));
      final cardId = await db.into(db.cards).insert(
          CardsCompanion.insert(deckId: deckId, front: 'あ', back: 'a', createdAt: DateTime(2026, 11, 1)));
      await review(cardId, [Grade.good, Grade.easy]);
    }

    final progress = await service.load(hiragana);
    expect(progress.deck, isNull);
    expect(progress.statusOf('あ', KanaSource.review), n);
    expect(counts(progress.count(KanaSource.review)), (0, 0, 104));
  });

  test('STATE-09 cartão apagado é Novo', () async {
    final deck = await addDeck('hiragana', 'Hiragana');
    final a = await cardOf(deck.id, 'あ');
    await review(a, [Grade.good]);
    await review(await cardOf(deck.id, 'い'), [Grade.good]);

    await CardService(db).delete(a);

    final progress = await service.load(hiragana);
    expect(progress.statusOf('あ', KanaSource.review), n);
    expect(progress.statusOf('い', KanaSource.review), l);
  });

  test('domínio: STATE-10 deck apagado deixa todos Novo pela revisão e o deck nulo', () async {
    final deck = await addDeck('katakana', 'Katakana');
    await review(await cardOf(deck.id, 'ア'), [Grade.good, Grade.easy]);
    expect((await service.load(katakana)).statusOf('ア', KanaSource.review), d);

    await DeckService(db).delete(deck.id);

    final progress = await service.load(katakana);
    expect(progress.deck, isNull);
    expect(counts(progress.count(KanaSource.review)), (0, 0, 104));
    for (final item in katakana.items) {
      expect(progress.statusOf(item.kana, KanaSource.review), n, reason: item.kana);
    }
  });

  test('domínio: PROG-01 contagens por grupo e geral nas três fontes', () async {
    final deck = await addDeck('hiragana', 'Hiragana');
    await review(await cardOf(deck.id, 'あ'), [Grade.good, Grade.easy]); // revisão: Aprendido
    await review(await cardOf(deck.id, 'い'), [Grade.good]); // revisão: Aprendendo
    await quizHits('う', 3); // quiz: Aprendido
    await quizHits('あ', 1); // quiz: Aprendendo
    await quizHits('え', 1); // quiz: Aprendendo
    await quizHits('が', 2); // quiz: Aprendendo
    await quizHits('っ', 3); // quiz: Aprendido
    await quizHits('ア', 3); // outro alfabeto: não conta no hiragana

    final p = await service.load(hiragana);

    expect(counts(p.count(KanaSource.review, group: KanaGroup.basic)), (1, 1, 46));
    expect(counts(p.count(KanaSource.review, group: KanaGroup.voiced)), (0, 0, 25));
    expect(counts(p.count(KanaSource.review)), (1, 1, 104));

    expect(counts(p.count(KanaSource.quiz, group: KanaGroup.basic)), (1, 2, 46));
    expect(counts(p.count(KanaSource.quiz, group: KanaGroup.voiced)), (0, 1, 25));
    expect(counts(p.count(KanaSource.quiz, group: KanaGroup.combo)), (0, 0, 33));
    expect(counts(p.count(KanaSource.quiz, group: KanaGroup.extra)), (1, 0, 1));
    expect(counts(p.count(KanaSource.quiz)), (2, 3, 105));

    expect(counts(p.count(KanaSource.combined, group: KanaGroup.basic)), (2, 2, 46));
    expect(counts(p.count(KanaSource.combined, group: KanaGroup.voiced)), (0, 1, 25));
    expect(counts(p.count(KanaSource.combined, group: KanaGroup.extra)), (1, 0, 1));
    expect(counts(p.count(KanaSource.combined)), (3, 3, 105));

    expect(p.statusOf('あ', KanaSource.combined), d);
    expect(p.statusOf('あ', KanaSource.quiz), l);
    expect(p.statusOf('う', KanaSource.review), n);
    expect(p.statusOf('う', KanaSource.combined), d);
  });

  test('domínio: PROG-02 total de 105 no hiragana e 127 no katakana em Somados e Quiz', () async {
    final hira = await service.load(hiragana);
    final kata = await service.load(katakana);
    for (final source in [KanaSource.combined, KanaSource.quiz]) {
      expect(counts(hira.count(source)), (0, 0, 105), reason: '$source');
      expect(counts(kata.count(source)), (0, 0, 127), reason: '$source');
      expect(counts(kata.count(source, group: KanaGroup.basic)), (0, 0, 46));
      expect(counts(kata.count(source, group: KanaGroup.voiced)), (0, 0, 25));
      expect(counts(kata.count(source, group: KanaGroup.combo)), (0, 0, 33));
      expect(counts(kata.count(source, group: KanaGroup.extra)), (0, 0, 23));
    }
  });

  test('domínio: PROG-04 na revisão os extras ficam fora do total e são Novo', () async {
    await addDeck('katakana', 'Katakana');
    await quizHits('ー', 3);
    await quizHits('ティ', 1);

    final p = await service.load(katakana);
    expect(counts(p.count(KanaSource.review)), (0, 0, 104));
    expect(counts(p.count(KanaSource.review, group: KanaGroup.extra)), (0, 0, 0));
    expect(p.statusOf('ー', KanaSource.review), n);
    expect(p.statusOf('ティ', KanaSource.review), n);
    expect(p.statusOf('ー', KanaSource.combined), d);
    expect(counts(p.count(KanaSource.combined)), (1, 1, 127));
  });
}
