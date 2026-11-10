import 'package:diving_down/data/database.dart';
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
  late DeckService decks;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    decks = DeckService(db);
  });

  test('DECK-01 deck salvo aparece na lista', () async {
    await decks.create('Japonês N5', DeckLanguage.ja);

    final list = await decks.list();
    expect(list, hasLength(1));
    expect(list.single.name, 'Japonês N5');
    expect(list.single.language, DeckLanguage.ja);
  });

  test('DECK-02 recusa nome vazio ou só espaços', () async {
    await expectLater(
        decks.create('', DeckLanguage.ja), throwsRule(RuleCode.deckNameEmpty));
    await expectLater(decks.create('   ', DeckLanguage.ja),
        throwsRule(RuleCode.deckNameEmpty));
    expect(await db.select(db.decks).get(), isEmpty);
  });

  test('DECK-03 recusa deck sem idioma', () async {
    await expectLater(decks.create('Japonês N5', null),
        throwsRule(RuleCode.deckLanguageMissing));
    expect(await db.select(db.decks).get(), isEmpty);
  });

  test('DECK-04 recusa nome repetido', () async {
    await decks.create('Japonês', DeckLanguage.ja);

    await expectLater(decks.create('Japonês', DeckLanguage.ja),
        throwsRule(RuleCode.deckNameTaken));
    await expectLater(decks.create('japonês ', DeckLanguage.en),
        throwsRule(RuleCode.deckNameTaken));
    await expectLater(decks.create('  JAPONÊS', DeckLanguage.pt),
        throwsRule(RuleCode.deckNameTaken));

    final rows = await db.select(db.decks).get();
    expect(rows.map((d) => d.name), ['Japonês']);
  });

  test('DECK-04 grava o nome sem os espaços das pontas', () async {
    await decks.create('  Inglês básico  ', DeckLanguage.en);

    final rows = await db.select(db.decks).get();
    expect(rows.single.name, 'Inglês básico');
  });

  test('EDIT-04 renomear segue regras do nome', () async {
    final ja = await decks.create('Japonês', DeckLanguage.ja);
    final en = await decks.create('Inglês', DeckLanguage.en);

    for (final name in ['', '   ']) {
      await expectLater(
          decks.rename(en.id, name), throwsRule(RuleCode.deckNameEmpty));
    }
    for (final name in ['Japonês', 'japonês ', ' JAPONÊS']) {
      await expectLater(
          decks.rename(en.id, name), throwsRule(RuleCode.deckNameTaken));
    }

    final rows = await (db.select(db.decks)
          ..orderBy([(d) => OrderingTerm(expression: d.id)]))
        .get();
    expect(rows.map((d) => (d.id, d.name)), [(ja.id, 'Japonês'), (en.id, 'Inglês')]);
  });

  test('EDIT-04 renomeia sem os espaços das pontas e aceita o próprio nome', () async {
    final en = await decks.create('Inglês', DeckLanguage.en);
    await decks.create('Japonês', DeckLanguage.ja);

    await decks.rename(en.id, '  Inglês básico  ');
    expect((await _deck(db, en.id)).name, 'Inglês básico');

    await decks.rename(en.id, 'INGLÊS BÁSICO');
    final renamed = await _deck(db, en.id);
    expect(renamed.name, 'INGLÊS BÁSICO');
    expect(renamed.language, DeckLanguage.en);
  });

  test('EDIT-05 apagar deck remove tudo dele', () async {
    final cards = CardService(db);
    final reviews = ReviewService(db, now: () => DateTime(2026, 11, 9, 12));
    final gone = await decks.create('Japonês', DeckLanguage.ja);
    final kept = await decks.create('Inglês', DeckLanguage.en);
    final g1 = await cards.add(gone.id, 'ありがとう', 'obrigado', 'arigatou');
    final g2 = await cards.add(gone.id, '漢字', 'kanji', null);
    final k1 = await cards.add(kept.id, 'dog', 'cachorro', null);
    await reviews.record(g1.id, Grade.good);
    await reviews.record(g2.id, Grade.again);
    await reviews.record(k1.id, Grade.good);

    await decks.delete(gone.id);

    final deckRows = await db.select(db.decks).get();
    expect(deckRows.map((d) => (d.id, d.name)), [(kept.id, 'Inglês')]);
    final cardRows = await db.select(db.cards).get();
    expect(cardRows.map((c) => (c.id, c.deckId, c.front)), [(k1.id, kept.id, 'dog')]);
    final reviewRows = await db.select(db.reviews).get();
    expect(reviewRows.map((r) => (r.cardId, r.grade)), [(k1.id, Grade.good)]);
  });

  Future<int> limitOf(int id) async =>
      (await (db.select(db.decks)..where((d) => d.id.equals(id))).getSingle()).newCardsPerDay;

  test('NEW-02 serviço grava limite de 0 a 999', () async {
    final deck = await decks.create('Japonês N5', DeckLanguage.ja);
    final other = await decks.create('Inglês', DeckLanguage.en);

    for (final (text, expected) in [('0', 0), ('999', 999), ('35', 35), (' 7 ', 7)]) {
      await decks.setNewCardsPerDay(deck.id, text);
      expect(await limitOf(deck.id), expected, reason: text);
    }
    expect(await limitOf(other.id), 20);
  });

  test('NEW-03 serviço recusa limite fora de 0 a 999', () async {
    final deck = await decks.create('Japonês N5', DeckLanguage.ja);
    await decks.setNewCardsPerDay(deck.id, '12');

    for (final text in ['-1', '1000', 'abc', '', '   ', '1.5', '0x10', '+5', '99999999999999999999']) {
      await expectLater(decks.setNewCardsPerDay(deck.id, text),
          throwsRule(RuleCode.newCardsLimitInvalid), reason: text);
      expect(await limitOf(deck.id), 12, reason: text);
    }
  });
}

Future<Deck> _deck(AppDatabase db, int id) =>
    (db.select(db.decks)..where((d) => d.id.equals(id))).getSingle();
