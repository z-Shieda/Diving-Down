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
        ));
  }

  /// DECK-04: compara sem diferenciar maiúsculas e ignorando espaços das pontas.
  /// A comparação é feita em Dart porque o `lower()` do SQLite só trata ASCII.
  Future<bool> nameTaken(String name) async {
    final key = normalizeName(name);
    final rows = await _db.select(_db.decks).get();
    return rows.any((d) => normalizeName(d.name) == key);
  }

  static String normalizeName(String name) => name.trim().toLowerCase();
}
