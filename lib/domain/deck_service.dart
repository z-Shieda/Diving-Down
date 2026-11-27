import 'package:drift/drift.dart';

import '../data/database.dart';
import 'rule_error.dart';

/// Regras de deck: DECK-01 a DECK-04.
class DeckService {
  DeckService(this._db);

  final AppDatabase _db;

  /// Lista de decks, por nome.
  Future<List<Deck>> list() {
    return (_db.select(_db.decks)..orderBy([(d) => OrderingTerm(expression: d.name)]))
        .get();
  }

  /// Cria um deck. O nome é gravado sem os espaços das pontas.
  Future<Deck> create(String name, DeckLanguage? language) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw const RuleError(RuleCode.deckNameEmpty);
    if (language == null) throw const RuleError(RuleCode.deckLanguageMissing);
    if (await nameTaken(trimmed)) throw const RuleError(RuleCode.deckNameTaken);

    return _db.into(_db.decks).insertReturning(DecksCompanion.insert(
          name: trimmed,
          language: language,
          createdAt: DateTime.now(),
          updatedAt: Value(nowMs()),
          updatedBy: Value(await _db.deviceId()),
        ));
  }

  /// EDIT-04: renomeia com as regras de DECK-02 e DECK-04. O próprio deck não conta
  /// como repetido, então mudar só maiúsculas ou espaços é aceito.
  Future<void> rename(int id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw const RuleError(RuleCode.deckNameEmpty);
    if (await nameTaken(trimmed, exceptId: id)) {
      throw const RuleError(RuleCode.deckNameTaken);
    }
    await (_db.update(_db.decks)..where((d) => d.id.equals(id)))
        .write(DecksCompanion(name: Value(trimmed), updatedAt: Value(nowMs()), updatedBy: Value(await _db.deviceId())));
  }

  /// NEW-02/NEW-03: [text] é o que foi digitado; só aceita inteiro de 0 a 999.
  Future<void> setNewCardsPerDay(int id, String text) async {
    final digits = text.trim();
    final limit = RegExp(r'^[0-9]+$').hasMatch(digits) ? int.tryParse(digits) : null;
    if (limit == null || limit > 999) {
      throw const RuleError(
          RuleCode.newCardsLimitInvalid, 'O limite precisa ser um número de 0 a 999.');
    }
    await (_db.update(_db.decks)..where((d) => d.id.equals(id)))
        .write(DecksCompanion(
            newCardsPerDay: Value(limit), updatedAt: Value(nowMs()), updatedBy: Value(await _db.deviceId())));
  }

  /// EDIT-05: apaga o deck, os cartões e as revisões dele, tudo ou nada. A marca do deck
  /// (MRG-05) cobre os cartões e as revisões nos outros aparelhos.
  Future<void> delete(int id) {
    return _db.transaction(() async {
      final deck = await (_db.select(_db.decks)..where((d) => d.id.equals(id))).getSingleOrNull();
      if (deck != null) await _db.markDeleted('deck', deck.uuid);
      final cardIds = _db.selectOnly(_db.cards)
        ..addColumns([_db.cards.id])
        ..where(_db.cards.deckId.equals(id));
      await (_db.delete(_db.reviews)..where((r) => r.cardId.isInQuery(cardIds))).go();
      await (_db.delete(_db.cards)..where((c) => c.deckId.equals(id))).go();
      await (_db.delete(_db.decks)..where((d) => d.id.equals(id))).go();
    });
  }

  /// DECK-04: compara sem diferenciar maiúsculas e ignorando espaços das pontas.
  /// A comparação é feita em Dart porque o `lower()` do SQLite só trata ASCII.
  Future<bool> nameTaken(String name, {int? exceptId}) async {
    final key = normalizeName(name);
    final rows = await _db.select(_db.decks).get();
    return rows.any((d) => d.id != exceptId && normalizeName(d.name) == key);
  }

  static String normalizeName(String name) => name.trim().toLowerCase();
}
