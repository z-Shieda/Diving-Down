import 'dart:convert';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/anki/anki_collection.dart';
import 'package:diving_down/domain/anki/anki_import_service.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/import_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final v4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

/// Antes de qualquer escrita dos testes: um `updatedAt` velho, para ver que a edição muda.
const old = 1000;

void main() {
  late AppDatabase db;
  late DeckService decks;
  late CardService cards;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    decks = DeckService(db);
    cards = CardService(db);
  });

  Future<Deck> deck(int id) => (db.select(db.decks)..where((d) => d.id.equals(id))).getSingle();
  Future<Card> card(int id) => (db.select(db.cards)..where((c) => c.id.equals(id))).getSingle();

  /// Deck e cartão gravados direto, com carimbo antigo de outro aparelho.
  Future<(int, int)> seeded() async {
    final deckId = await db.into(db.decks).insert(DecksCompanion.insert(
          name: 'Japonês N5',
          language: DeckLanguage.ja,
          createdAt: DateTime(2026, 11, 1),
          updatedAt: const Value(old),
          updatedBy: const Value('outro'),
        ));
    final cardId = await db.into(db.cards).insert(CardsCompanion.insert(
          deckId: deckId,
          front: '今日',
          back: 'hoje',
          createdAt: DateTime(2026, 11, 1),
          updatedAt: const Value(old),
          updatedBy: const Value('outro'),
        ));
    return (deckId, cardId);
  }

  /// [at] dentro da janela [before]..agora, em ms.
  Matcher stampedSince(int before) => inInclusiveRange(before, DateTime.now().millisecondsSinceEpoch);

  test('MRG-06 o id do aparelho nasce uma vez e não muda', () async {
    final id = await db.deviceId();
    expect(id, matches(v4));
    expect(await db.deviceId(), id);
    final rows = await db.select(db.syncState).get();
    expect(rows.map((r) => (r.key, r.value)), [('deviceId', id)]);
  });

  test('MRG-06 criar deck grava uuid, updatedAt e o aparelho', () async {
    final before = DateTime.now().millisecondsSinceEpoch;
    final a = await decks.create('Japonês N5', DeckLanguage.ja);
    final b = await decks.create('Inglês', DeckLanguage.en);

    expect(a.uuid, matches(v4));
    expect(b.uuid, isNot(a.uuid));
    expect(a.updatedAt, stampedSince(before));
    expect(a.updatedBy, await db.deviceId());
  });

  test('MRG-03 renomear deck carimba updatedAt e updatedBy e mantém o uuid', () async {
    final (deckId, _) = await seeded();
    final uuid = (await deck(deckId)).uuid;
    final before = DateTime.now().millisecondsSinceEpoch;

    await decks.rename(deckId, 'Japonês N4');

    final after = await deck(deckId);
    expect(after.name, 'Japonês N4');
    expect(after.uuid, uuid);
    expect(after.updatedAt, stampedSince(before));
    expect(after.updatedBy, await db.deviceId());
  });

  test('MRG-03 mudar o limite de novos carimba updatedAt e updatedBy', () async {
    final (deckId, _) = await seeded();
    final before = DateTime.now().millisecondsSinceEpoch;

    await decks.setNewCardsPerDay(deckId, '7');

    final after = await deck(deckId);
    expect(after.newCardsPerDay, 7);
    expect(after.updatedAt, stampedSince(before));
    expect(after.updatedBy, await db.deviceId());
  });

  test('MRG-06 criar cartão grava uuid, updatedAt e o aparelho', () async {
    final (deckId, seededCard) = await seeded();
    final before = DateTime.now().millisecondsSinceEpoch;

    final created = await cards.add(deckId, '明日', 'amanhã', 'あした');

    expect(created.uuid, matches(v4));
    expect(created.uuid, isNot((await card(seededCard)).uuid));
    expect(created.updatedAt, stampedSince(before));
    expect(created.updatedBy, await db.deviceId());
  });

  test('MRG-03 editar cartão carimba updatedAt e updatedBy e mantém o uuid', () async {
    final (_, cardId) = await seeded();
    final uuid = (await card(cardId)).uuid;
    final before = DateTime.now().millisecondsSinceEpoch;

    await cards.update(cardId, '今日', 'o dia de hoje', 'きょう');

    final after = await card(cardId);
    expect(after.back, 'o dia de hoje');
    expect(after.uuid, uuid);
    expect(after.updatedAt, stampedSince(before));
    expect(after.updatedBy, await db.deviceId());
  });

  test('MRG-06 importar arquivo da 001 dá uuid e updatedAt novos ao deck, cartões e revisões', () async {
    final before = DateTime.now().millisecondsSinceEpoch;
    final imported = await ImportService(db).importDeck(jsonEncode({
      'versao_formato': 1,
      'deck': {'nome': 'Japonês N5', 'idioma': 'ja'},
      'cartoes': [
        {'frente': 'ありがとう', 'verso': 'obrigado', 'leitura': 'arigatou'},
        {'frente': '漢字', 'verso': 'kanji', 'leitura': null},
      ],
      'revisoes': [
        {'cartao': 0, 'acertou': true, 'data': '2026-11-09T17:30:05.000Z'},
      ],
    }));

    expect(imported.uuid, matches(v4));
    expect(imported.updatedAt, stampedSince(before));
    final made = await cards.listByDeck(imported.id);
    expect(made, hasLength(2));
    for (final c in made) {
      expect(c.uuid, matches(v4));
      expect(c.updatedAt, stampedSince(before));
    }
    final reviews = await db.select(db.reviews).get();
    expect(reviews.single.uuid, matches(v4));
    expect({imported.uuid, ...made.map((c) => c.uuid), reviews.single.uuid}, hasLength(4));
  });

  test('MRG-06 importar do Anki dá uuid e updatedAt novos ao deck e aos cartões', () async {
    const type = AnkiNoteType(id: 2, name: 'Basic', fields: ['Front', 'Back'], isCloze: false);
    AnkiNote note(int id, String front) => AnkiNote(
          id: id,
          noteTypeId: 2,
          fields: [front, 'verso'],
          deckId: 10,
          deckName: 'Anki',
          isCloze: false,
          reviews: const [],
        );
    final before = DateTime.now().millisecondsSinceEpoch;

    await AnkiImportService(db).importWith(
      AnkiCollection(noteTypes: const [type], notes: [note(1, 'あ'), note(2, 'い')]),
      {2: const AnkiFieldMapping(front: 0, back: 1)},
      DeckLanguage.ja,
    );

    final made = await db.select(db.decks).get();
    expect(made.single.uuid, matches(v4));
    expect(made.single.updatedAt, stampedSince(before));
    final madeCards = await cards.listByDeck(made.single.id);
    expect(madeCards, hasLength(2));
    for (final c in madeCards) {
      expect(c.uuid, matches(v4));
      expect(c.updatedAt, stampedSince(before));
    }
    expect(madeCards[0].uuid, isNot(madeCards[1].uuid));
  });
}
