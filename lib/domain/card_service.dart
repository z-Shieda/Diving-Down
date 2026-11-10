import 'package:drift/drift.dart';

import '../data/database.dart';
import 'rule_error.dart';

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

  Future<Card> add(int deckId, String front, String back, String? reading) async {
    _validate(front, back);
    return _db.into(_db.cards).insertReturning(CardsCompanion.insert(
          deckId: deckId,
          front: front,
          back: back,
          reading: Value(_reading(reading)),
          createdAt: DateTime.now(),
        ));
  }

  static void _validate(String front, String back) {
    if (front.trim().isEmpty || back.trim().isEmpty) {
      throw const RuleError(RuleCode.cardFieldsEmpty);
    }
  }

  static String? _reading(String? reading) =>
      (reading == null || reading.isEmpty) ? null : reading;
}
