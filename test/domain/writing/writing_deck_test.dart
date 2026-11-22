import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:diving_down/domain/writing/writing_deck.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const missing = 'Sem leitura e significado no app para este kanji.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late WritingHistoryService history;
  late WritingDeck writingDeck;
  final at = DateTime(2026, 11, 22, 9, 0, 0);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    history = WritingHistoryService(
        db, KanjiDictionary.parse(await rootBundle.loadString('assets/writing/kanji_v1.json')));
    writingDeck = WritingDeck(db, history);
  });
  tearDown(() => db.close());

  Future<List<Deck>> writtenDecks() async =>
      [for (final d in await DeckService(db).list()) if (d.name == 'Kanji escritos') d];

  Future<List<String>> fronts() async {
    final deck = (await writtenDecks()).single;
    return [for (final c in await CardService(db).listByDeck(deck.id)) c.front];
  }

  test('DECK-01 cria o deck Kanji escritos', () async {
    await history.recordCandidate('日', at);
    await history.recordCandidate('月', at.add(const Duration(minutes: 1)));
    expect(await writtenDecks(), isEmpty);

    final added = await writingDeck.addAllToDeck(missingBack: missing);

    expect(added, 2);
    final decks = await writtenDecks();
    expect(decks, hasLength(1));
    expect(decks.single.language, DeckLanguage.ja);
    expect(await fronts(), unorderedEquals(['日', '月']));
  });

  test('DECK-02 acrescenta só os que faltam', () async {
    await history.recordCandidate('日月', at);
    expect(await writingDeck.addAllToDeck(missingBack: missing), 2);

    // Independent Test: escrever 火 e adicionar de novo: 1 novo, deck com 3.
    await history.recordCandidate('火', at.add(const Duration(minutes: 5)));
    await history.recordCandidate('日', at.add(const Duration(minutes: 6)));
    expect(await writingDeck.addAllToDeck(missingBack: missing), 1);
    expect(await writtenDecks(), hasLength(1), reason: 'o mesmo deck, sem criar outro');
    final now = await fronts();
    expect(now, hasLength(3));
    expect(now, unorderedEquals(['日', '月', '火']));

    // Nada novo: 0 adicionados.
    expect(await writingDeck.addAllToDeck(missingBack: missing), 0);
    expect(await fronts(), hasLength(3));
  });

  test('DECK-03 cartão no formato do catálogo', () async {
    await history.recordCandidate('日一龘', at);
    await writingDeck.addAllToDeck(missingBack: missing);

    final deck = (await writtenDecks()).single;
    final cards = {for (final c in await CardService(db).listByDeck(deck.id)) c.front: c};
    // Frente: o kanji. Verso: significado, on e kun, uma linha cada, como no catálogo (sem exemplo).
    expect(cards['日']!.back, 'dia; sol; Japão\nニチ、ジツ\nひ、-び、-か');
    expect(cards['一']!.back, 'um\nイチ、イツ\nひと-、ひと(つ)');
    expect(cards['日']!.reading, isNull);
    // O mesmo formato do verso dos cartões de kanji do catálogo, linha a linha.
    final catalog = const CatalogDeck(id: 'x', kind: CatalogDeckKind.kanji, kanji: [
      KanjiEntry(
        kanji: '日',
        frequency: 1,
        meaning: 'dia; sol; Japão',
        on: ['ニチ', 'ジツ'],
        kun: ['ひ', '-び', '-か'],
        example: KanjiExample(writing: '今日', kana: 'きょう', translation: 'hoje'),
      ),
    ]).cards().single;
    expect(catalog.back, '${cards['日']!.back}\n今日 (きょう) hoje');
    // Kanji fora do conjunto do app: o aviso no verso.
    expect(cards['龘']!.back, missing);
  });
}
