import '../data/database.dart';

/// Os números e a ordem do lobby, a partir dos decks e dos cartões para hoje.
class LobbySummary {
  LobbySummary(List<Deck> decks, this.dueToday) : _decks = [...decks]..sort(_byDueThenName(dueToday));

  /// Cartões para hoje por id de deck; deck ausente conta 0.
  final Map<int, int> dueToday;

  /// Todos os decks, por cartões para hoje (maior primeiro) e depois nome.
  final List<Deck> _decks;

  static const _shown = 5;

  int dueOf(Deck deck) => dueToday[deck.id] ?? 0;

  /// LOBBY-10: soma dos "para hoje" dos decks.
  int get totalToday => _decks.fold(0, (sum, d) => sum + dueOf(d));

  /// LOBBY-17, LOBBY-41: até 5 decks na ordem do lobby.
  List<Deck> get topDecks => _decks.take(_shown).toList();

  /// "Ver todos" só com mais de 5 decks.
  bool get hasMore => _decks.length > _shown;

  /// LOBBY-11: o deck com mais cartões para hoje, empate pelo nome; nulo sem cartões.
  Deck? get nextToReview => _decks.isNotEmpty && dueOf(_decks.first) > 0 ? _decks.first : null;

  /// LOBBY-23 a LOBBY-25: decks que a rodada de fala aceita.
  List<Deck> get japaneseDecks => [for (final d in _decks) if (d.language == DeckLanguage.ja) d];

  /// LOBBY-48: decks com cartões para hoje, na ordem de Meus decks e depois os demais.
  List<Deck> get todayLine => [for (final d in _decks) if (dueOf(d) > 0) d];

  static int Function(Deck, Deck) _byDueThenName(Map<int, int> due) => (a, b) {
        final byDue = (due[b.id] ?? 0).compareTo(due[a.id] ?? 0);
        return byDue != 0 ? byDue : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      };
}
