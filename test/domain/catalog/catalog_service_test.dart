import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher throwsRule(RuleCode code) => throwsA(isA<RuleError>().having((e) => e.code, 'code', code));

const hiragana = CatalogDeck(id: 'hiragana', kind: CatalogDeckKind.kana, kana: ['あ', 'い', 'う', 'え', 'お']);
const katakana = CatalogDeck(id: 'katakana', kind: CatalogDeckKind.kana, kana: ['ア', 'イ']);
const kanji = CatalogDeck(id: 'kanji-basicos', kind: CatalogDeckKind.kanji, kanji: [
  KanjiEntry(
    kanji: '日',
    frequency: 1,
    meaning: 'dia; sol',
    on: ['ニチ', 'ジツ'],
    kun: ['ひ', 'か'],
    example: KanjiExample(writing: '日本', kana: 'にほん', translation: 'Japão'),
  ),
  KanjiEntry(
    kanji: '一',
    frequency: 2,
    meaning: 'um',
    on: ['イチ', 'イツ'],
    kun: ['ひと', 'ひとつ'],
    example: KanjiExample(writing: '一人', kana: 'ひとり', translation: 'uma pessoa'),
  ),
]);

void main() {
  late AppDatabase db;
  late CatalogService service;
  late DeckService decks;
  final now = DateTime(2026, 11, 12, 10, 0, 0);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    service = CatalogService(db, now: () => now);
    decks = DeckService(db);
  });

  Future<(int, int)> rowCounts() async =>
      ((await db.select(db.decks).get()).length, (await db.select(db.cards).get()).length);

  test('CAT-02 adicionar cria o deck com os cartões na ordem do catálogo', () async {
    final deck = await service.add(hiragana, 'Hiragana');

    expect(deck.name, 'Hiragana');
    final cards = await CardService(db).listByDeck(deck.id);
    expect(cards.map((c) => (c.front, c.back, c.reading, c.createdAt)), [
      ('あ', 'a', null, now),
      ('い', 'i', null, now),
      ('う', 'u', null, now),
      ('え', 'e', null, now),
      ('お', 'o', null, now),
    ]);

    final k = await service.add(kanji, 'Kanji básicos');
    expect((await CardService(db).listByDeck(k.id)).map((c) => (c.front, c.back)), [
      ('日', 'dia; sol\nニチ、ジツ\nひ、か\n日本 (にほん) Japão'),
      ('一', 'um\nイチ、イツ\nひと、ひとつ\n一人 (ひとり) uma pessoa'),
    ]);
  });

  test('CAT-03 item adicionado aparece em addedIds e não pode ser adicionado de novo', () async {
    expect(await service.addedIds(), isEmpty);
    await service.add(hiragana, 'Hiragana');

    expect(await service.addedIds(), {'hiragana'});
    await expectLater(service.add(hiragana, 'Hiragana'), throwsRule(RuleCode.catalogAlreadyAdded));
    expect(await rowCounts(), (1, 5));

    await service.add(katakana, 'Katakana');
    expect(await service.addedIds(), {'hiragana', 'katakana'});
  });

  test('CAT-04 apagar o deck do catálogo libera o item', () async {
    final deck = await service.add(hiragana, 'Hiragana');
    await service.add(katakana, 'Katakana');

    await decks.delete(deck.id);

    expect(await service.addedIds(), {'katakana'});
    final again = await service.add(hiragana, 'Hiragana');
    expect(again.name, 'Hiragana');
    expect(await service.addedIds(), {'hiragana', 'katakana'});
  });

  test('CAT-05 renomear o deck do catálogo mantém o item adicionado', () async {
    final deck = await service.add(katakana, 'Katakana');

    await decks.rename(deck.id, 'Meu katakana');

    expect(await service.addedIds(), {'katakana'});
    await expectLater(service.add(katakana, 'Katakana'), throwsRule(RuleCode.catalogAlreadyAdded));
  });

  test('CAT-06 nome de deck do usuário repetido vira cópia', () async {
    await decks.create('Hiragana', DeckLanguage.ja);
    final first = await service.add(hiragana, 'Hiragana');
    expect(first.name, 'Hiragana (cópia)');

    await decks.create('Katakana', DeckLanguage.ja);
    await decks.create('Katakana (cópia)', DeckLanguage.en);
    final second = await service.add(katakana, 'Katakana');
    expect(second.name, 'Katakana (cópia 2)');
  });

  test('CAT-07 falha no meio não cria deck nem cartão', () async {
    await decks.create('Existente', DeckLanguage.en);
    await db.customStatement('''
      CREATE TRIGGER falha_no_meio BEFORE INSERT ON cards
      WHEN (SELECT COUNT(*) FROM cards) >= 2
      BEGIN SELECT RAISE(ABORT, 'falha no meio'); END
    ''');

    await expectLater(service.add(hiragana, 'Hiragana'), throwsA(isA<Exception>()));

    expect(await rowCounts(), (1, 0));
    expect((await decks.list()).map((d) => d.name), ['Existente']);
    expect(await service.addedIds(), isEmpty);
  });

  test('CAT-08 deck do catálogo em japonês com 20 novos', () async {
    for (final d in [hiragana, katakana, kanji]) {
      final deck = await service.add(d, d.id);
      final row = await (db.select(db.decks)..where((x) => x.id.equals(deck.id))).getSingle();
      expect((row.language, row.newCardsPerDay, row.catalogId), (DeckLanguage.ja, 20, d.id));
    }
  });
}
