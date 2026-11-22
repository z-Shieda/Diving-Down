import '../../data/database.dart';
import '../card_service.dart';
import '../catalog/catalog.dart';
import '../deck_service.dart';
import 'writing_history_service.dart';

/// O histórico vira o deck "Kanji escritos" (DECK-01 a DECK-03).
class WritingDeck {
  WritingDeck(this._db, this._history) : _decks = DeckService(_db), _cards = CardService(_db);

  final AppDatabase _db;
  final WritingHistoryService _history;
  final DeckService _decks;
  final CardService _cards;

  static const deckName = 'Kanji escritos';

  /// Cria o deck na primeira vez (DECK-01) e acrescenta um cartão para cada kanji do histórico que
  /// ainda não tem cartão nele (DECK-02), na ordem do histórico. Devolve quantos cartões entraram.
  /// O verso segue o formato dos cartões de kanji do catálogo (DECK-03); kanji fora do conjunto do
  /// app, sem leitura nem significado, recebe [missingBack].
  Future<int> addAllToDeck({required String missingBack}) => _db.transaction(() async {
        final key = DeckService.normalizeName(deckName);
        final existing = (await _decks.list()).where((d) => DeckService.normalizeName(d.name) == key);
        final deck = existing.isNotEmpty ? existing.first : await _decks.create(deckName, DeckLanguage.ja);
        final fronts = {for (final c in await _cards.listByDeck(deck.id)) c.front};
        var added = 0;
        for (final entry in await _history.list()) {
          if (fronts.contains(entry.kanji)) continue;
          final info = entry.info;
          final back = info == null
              ? missingBack
              : kanjiCardBack(meaning: entry.meaning, on: info.onKana, kun: info.kunKana);
          await _cards.add(deck.id, entry.kanji, back, null);
          added++;
        }
        return added;
      });
}
