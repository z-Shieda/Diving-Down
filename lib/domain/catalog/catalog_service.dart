import 'package:drift/drift.dart';

import '../../data/database.dart';
import '../deck_service.dart';
import '../import_service.dart';
import '../rule_error.dart';
import 'catalog.dart';

/// Decks do catálogo que viram decks do usuário (CAT-02 a CAT-08).
class CatalogService {
  CatalogService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// CAT-03/CAT-04: ids do catálogo com um deck existente, renomeado ou não (CAT-05).
  Future<Set<String>> addedIds() async {
    final query = _db.selectOnly(_db.decks, distinct: true)
      ..addColumns([_db.decks.catalogId])
      ..where(_db.decks.catalogId.isNotNull());
    return {for (final row in await query.get()) row.read(_db.decks.catalogId)!};
  }

  /// Cria o deck [name] com todos os cartões de [deck], na ordem do catálogo, numa
  /// transação (CAT-07). Item já adicionado: [RuleCode.catalogAlreadyAdded].
  Future<Deck> add(CatalogDeck deck, String name) {
    return _db.transaction(() async {
      if ((await addedIds()).contains(deck.id)) {
        throw const RuleError(RuleCode.catalogAlreadyAdded);
      }
      final createdAt = _now();
      final device = await _db.deviceId();
      final deckUuid = await _db.unusedUuid(stableUuid('dd:catalogo:${deck.id}'), entity: 'deck');
      final created = await _db.into(_db.decks).insertReturning(DecksCompanion.insert(
            name: await ImportService.freeName(DeckService(_db), name),
            language: DeckLanguage.ja,
            createdAt: createdAt,
            newCardsPerDay: const Value(20),
            catalogId: Value(deck.id),
            uuid: Value(deckUuid),
            updatedAt: Value(createdAt.millisecondsSinceEpoch),
            updatedBy: Value(device),
          ));
      // SPEC_DEVIATION: o design dá UUID v5 só ao deck do catálogo; os cartões também ganham
      // v5 (`<uuid do deck>|<posição no catálogo>`).
      // Reason: com v4 nos cartões, o mesmo deck adicionado em dois aparelhos juntaria cartões
      // repetidos (mesmo deck, cartões com uuid diferentes).
      var position = 0;
      // Mesmo createdAt em todos: a fila de novos segue a ordem de inserção (id).
      for (final c in deck.cards()) {
        await _db.into(_db.cards).insert(CardsCompanion.insert(
              deckId: created.id,
              front: c.front,
              back: c.back,
              reading: Value(c.reading),
              createdAt: createdAt,
              uuid: Value(await _db.unusedUuid(stableUuid('$deckUuid|${position++}'), entity: 'card')),
              updatedAt: Value(createdAt.millisecondsSinceEpoch),
              updatedBy: Value(device),
            ));
      }
      return created;
    });
  }
}
