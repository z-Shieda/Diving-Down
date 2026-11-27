import 'package:drift/drift.dart';

import '../data/database.dart';
import 'catalog/catalog.dart';
import 'rule_error.dart';
import 'speech/speech_text.dart';
import 'typing/reading_answers.dart';

/// Regras de cartão: CARD-01 a CARD-04.
///
/// Frente, verso e leitura são gravados exatamente como digitados (CARD-04):
/// nada é aparado nem normalizado. Só a validação trata "só espaços" como vazio.
/// Leitura `""` é gravada como `null` (sem leitura); qualquer outro texto fica como veio.
class CardService {
  CardService(this._db);

  final AppDatabase _db;

  /// Cartões do deck, na ordem em que foram criados.
  Future<List<Card>> listByDeck(int deckId) {
    return (_db.select(_db.cards)
          ..where((c) => c.deckId.equals(deckId))
          ..orderBy([(c) => OrderingTerm(expression: c.id)]))
        .get();
  }

  /// FALA-05: cartões do deck com pelo menos uma revisão (prática conta) e
  /// texto japonês para falar ([SpeechText.forCard] não nulo), na ordem de criação.
  Future<List<Card>> speakableCards(int deckId) async {
    final deck = await (_db.select(_db.decks)..where((d) => d.id.equals(deckId))).getSingle();
    final reviewed = _db.selectOnly(_db.reviews)..addColumns([_db.reviews.cardId]);
    final cards = await (_db.select(_db.cards)
          ..where((c) => c.deckId.equals(deckId) & c.id.isInQuery(reviewed))
          ..orderBy([(c) => OrderingTerm(expression: c.id)]))
        .get();
    return cards
        .where((c) =>
            SpeechText.forCard(language: deck.language, front: c.front, reading: c.reading) != null)
        .toList();
  }

  /// DIG-02: cartões do deck em japonês com pelo menos uma revisão, kanji na
  /// frente e pelo menos uma leitura aceita só de kana ([ReadingAnswers.forCard];
  /// kanji do catálogo pelas leituras do KANJIDIC em [kanji]), na ordem de criação.
  Future<List<Card>> typeableCards(int deckId, {Map<String, KanjiEntry> kanji = const {}}) async {
    final deck = await (_db.select(_db.decks)..where((d) => d.id.equals(deckId))).getSingle();
    if (deck.language != DeckLanguage.ja) return const [];
    final reviewed = _db.selectOnly(_db.reviews)..addColumns([_db.reviews.cardId]);
    final cards = await (_db.select(_db.cards)
          ..where((c) => c.deckId.equals(deckId) & c.id.isInQuery(reviewed))
          ..orderBy([(c) => OrderingTerm(expression: c.id)]))
        .get();
    return cards
        .where((c) =>
            ReadingAnswers.hasKanji(c.front) &&
            ReadingAnswers.forCard(reading: c.reading, kanji: kanji[c.front]).isNotEmpty)
        .toList();
  }

  Future<Card> add(int deckId, String front, String back, String? reading) async {
    _validate(front, back);
    return _db.into(_db.cards).insertReturning(CardsCompanion.insert(
          deckId: deckId,
          front: front,
          back: back,
          reading: Value(_reading(reading)),
          createdAt: DateTime.now(),
          updatedAt: Value(nowMs()),
          updatedBy: Value(await _db.deviceId()),
        ));
  }

  /// EDIT-01: a edição segue as mesmas regras de [add].
  Future<void> update(int id, String front, String back, String? reading) async {
    _validate(front, back);
    await (_db.update(_db.cards)..where((c) => c.id.equals(id))).write(CardsCompanion(
      front: Value(front),
      back: Value(back),
      reading: Value(_reading(reading)),
      updatedAt: Value(nowMs()),
      updatedBy: Value(await _db.deviceId()),
    ));
  }

  /// EDIT-03: apaga o cartão e as revisões dele, tudo ou nada, com a marca de apagado (MRG-04).
  Future<void> delete(int id) {
    return _db.transaction(() async {
      final card = await (_db.select(_db.cards)..where((c) => c.id.equals(id))).getSingleOrNull();
      if (card != null) await _db.markDeleted('card', card.uuid);
      await (_db.delete(_db.reviews)..where((r) => r.cardId.equals(id))).go();
      await (_db.delete(_db.cards)..where((c) => c.id.equals(id))).go();
    });
  }

  static void _validate(String front, String back) {
    if (front.trim().isEmpty || back.trim().isEmpty) {
      throw const RuleError(RuleCode.cardFieldsEmpty);
    }
  }

  static String? _reading(String? reading) =>
      (reading == null || reading.isEmpty) ? null : reading;
}
