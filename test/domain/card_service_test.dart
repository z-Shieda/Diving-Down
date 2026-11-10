import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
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
}
