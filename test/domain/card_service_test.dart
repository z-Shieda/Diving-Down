import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher throwsRule(RuleCode code) =>
    throwsA(isA<RuleError>().having((e) => e.code, 'code', code));

void main() {
  late AppDatabase db;
  late CardService cards;
  late Deck deck;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    cards = CardService(db);
    deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  });

  test('CARD-01 cartão salvo aparece na lista', () async {
    await cards.add(deck.id, 'ありがとう', 'obrigado', 'arigatou');

    final list = await cards.listByDeck(deck.id);
    expect(list, hasLength(1));
    expect(list.single.deckId, deck.id);
    expect(list.single.front, 'ありがとう');
    expect(list.single.back, 'obrigado');
    expect(list.single.reading, 'arigatou');
  });

  test('CARD-02 recusa frente ou verso vazio', () async {
    final invalid = [
      ('', 'obrigado'),
      ('ありがとう', ''),
      ('   ', 'obrigado'),
      ('ありがとう', ' \t '),
      ('', ''),
    ];
    for (final (front, back) in invalid) {
      await expectLater(cards.add(deck.id, front, back, null),
          throwsRule(RuleCode.cardFieldsEmpty),
          reason: 'frente "$front", verso "$back"');
    }
    expect(await db.select(db.cards).get(), isEmpty);
  });

  test('CARD-03 aceita leitura vazia', () async {
    await cards.add(deck.id, '漢字', 'kanji', '');
    await cards.add(deck.id, '水', 'água', null);

    final list = await cards.listByDeck(deck.id);
    expect(list.map((c) => c.front), ['漢字', '水']);
    expect(list.map((c) => c.back), ['kanji', 'água']);
  });

  test('CARD-04 preserva texto Unicode', () async {
    await cards.add(deck.id, 'ありがとう', 'coração', 'arigatou');
    await cards.add(deck.id, '漢字', ' coração ', 'かんじ');

    final rows = await (db.select(db.cards)..orderBy([(c) => OrderingTerm(expression: c.id)])).get();
    expect(rows[0].front, 'ありがとう');
    expect(rows[0].back, 'coração');
    expect(rows[0].reading, 'arigatou');
    expect(rows[1].front, '漢字');
    expect(rows[1].back, ' coração ');
    expect(rows[1].reading, 'かんじ');
  });

  test('EDIT-01 edição segue regras do cartão', () async {
    final c = await cards.add(deck.id, 'ありがとう', 'obrigado', 'arigatou');

    final invalid = [
      ('ありがとう', ''),
      ('ありがとう', '   '),
      ('', 'obrigado'),
      (' ', 'obrigado'),
    ];
    for (final (front, back) in invalid) {
      await expectLater(cards.update(c.id, front, back, 'arigatou'),
          throwsRule(RuleCode.cardFieldsEmpty),
          reason: 'frente "$front", verso "$back"');
    }

    final row = (await db.select(db.cards).get()).single;
    expect((row.front, row.back, row.reading), ('ありがとう', 'obrigado', 'arigatou'));
  });

  test('EDIT-01 edição válida grava o texto como digitado', () async {
    final c = await cards.add(deck.id, 'ありがとう', 'obrigado', 'arigatou');

    await cards.update(c.id, 'ありがとう ', 'obrigada', 'arigatō');

    final row = (await db.select(db.cards).get()).single;
    expect((row.id, row.front, row.back, row.reading),
        (c.id, 'ありがとう ', 'obrigada', 'arigatō'));
  });

  test('EDIT-03 apagar cartão remove revisões', () async {
    final reviews = ReviewService(db, now: () => DateTime(2026, 11, 9, 12));
    final gone = await cards.add(deck.id, 'ありがとう', 'obrigado', 'arigatou');
    final kept = await cards.add(deck.id, '漢字', 'kanji', null);
    await reviews.record(gone.id, Grade.good);
    await reviews.record(gone.id, Grade.again);
    await reviews.record(kept.id, Grade.again);

    await cards.delete(gone.id);

    final cardRows = await db.select(db.cards).get();
    expect(cardRows.map((c) => (c.id, c.front)), [(kept.id, '漢字')]);
    final reviewRows = await db.select(db.reviews).get();
    expect(reviewRows.map((r) => (r.cardId, r.grade)), [(kept.id, Grade.again)]);
    final deckRows = await db.select(db.decks).get();
    expect(deckRows.map((d) => d.id), [deck.id]);
  });

  test('FALA-05 elegível é revisado e tem japonês', () async {
    final reviews = ReviewService(db);
    final notReviewed = await cards.add(deck.id, '猫', 'gato', 'ねこ');
    final practiced = await cards.add(deck.id, '先生', 'professor', 'せんせい');
    await reviews.record(practiced.id, Grade.good, practice: true);
    final reviewed = await cards.add(deck.id, '水', 'água', null);
    await reviews.record(reviewed.id, Grade.again);
    final romajiOnly = await cards.add(deck.id, 'inu', 'cachorro', 'inu');
    await reviews.record(romajiOnly.id, Grade.good);
    final other = await DeckService(db).create('Outro', DeckLanguage.ja);
    final otherCard = await cards.add(other.id, '本', 'livro', 'ほん');
    await reviews.record(otherCard.id, Grade.good);

    final speakable = await cards.speakableCards(deck.id);
    expect(speakable.map((c) => c.id), [practiced.id, reviewed.id]);
    expect(speakable.map((c) => c.id), isNot(contains(notReviewed.id)));
  });

  test('DIG-02 só cartões revisados com kanji e leitura em kana', () async {
    final reviews = ReviewService(db);
    Future<Card> reviewed(int deckId, String front, String? reading) async {
      final c = await cards.add(deckId, front, 'significado', reading);
      await reviews.record(c.id, Grade.good);
      return c;
    }

    final kyou = await reviewed(deck.id, '今日', 'きょう');
    final notReviewed = await cards.add(deck.id, '猫', 'gato', 'ねこ');
    final practiced = await cards.add(deck.id, '先生', 'professor', 'せんせい');
    await reviews.record(practiced.id, Grade.again, practice: true);
    await reviewed(deck.id, 'ねこ', 'ねこ');
    await reviewed(deck.id, '犬', 'inu');
    await reviewed(deck.id, '水', null);
    await reviewed(deck.id, '本', ' ');
    final mixed = await reviewed(deck.id, '日本', 'nihon、にほん');
    final catalog = await reviewed(deck.id, '日', null);
    final english = await DeckService(db).create('English', DeckLanguage.en);
    await reviewed(english.id, '今日', 'きょう');

    const nichi = KanjiEntry(
      kanji: '日',
      frequency: 1,
      meaning: 'dia',
      on: ['ニチ'],
      kun: ['ひ'],
      example: KanjiExample(writing: '日本', kana: 'にほん', translation: 'Japão'),
    );
    final typeable = await cards.typeableCards(deck.id, kanji: {'日': nichi});
    expect(typeable.map((c) => c.id), [kyou.id, practiced.id, mixed.id, catalog.id]);
    expect(typeable.map((c) => c.id), isNot(contains(notReviewed.id)));

    // Sem as leituras do catálogo, 日 sem leitura fica de fora.
    final withoutCatalog = await cards.typeableCards(deck.id);
    expect(withoutCatalog.map((c) => c.id), [kyou.id, practiced.id, mixed.id]);

    // Deck que não é em japonês não tem cartões para digitar.
    expect(await cards.typeableCards(english.id), isEmpty);
  });
}
