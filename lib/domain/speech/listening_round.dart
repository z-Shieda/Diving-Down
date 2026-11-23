import 'dart:math';

import '../../data/database.dart';

/// Estado de uma rodada de ouvir: quais cartões entram e em que ordem
/// (OUVIR-01, OUVIR-02, EDGE-05) e as opções de cada palavra (OUVIR-07, EDGE-02).
class ListeningRound {
  ListeningRound._(this.cards, this._options);

  /// Até [size] cartões dos [eligible], sem repetir: primeiro os que estão em
  /// [dueIds] (sorteados entre si), depois os outros sorteados (OUVIR-01,
  /// OUVIR-02); todos quando há menos (EDGE-05).
  factory ListeningRound.start(List<Card> eligible, Set<int> dueIds, {Random? random, int size = 10}) {
    final rnd = random ?? Random();
    final due = [for (final c in eligible) if (dueIds.contains(c.id)) c]..shuffle(rnd);
    final rest = [for (final c in eligible) if (!dueIds.contains(c.id)) c]..shuffle(rnd);
    final picked = List<Card>.unmodifiable([...due, ...rest].take(size));
    return ListeningRound._(picked, [for (final c in picked) _optionsFor(c, eligible, rnd)]);
  }

  /// EDGE-03: pelo menos 2 versos diferentes entre os elegíveis.
  static bool hasEnoughMeanings(List<Card> eligible) => {for (final c in eligible) c.back}.length >= 2;

  /// O verso certo e até 3 versos diferentes dos outros elegíveis, em ordem
  /// sorteada (OUVIR-07); menos quando o deck não tem (EDGE-02).
  static List<String> _optionsFor(Card card, List<Card> eligible, Random rnd) {
    final wrong = {for (final c in eligible) c.back}..remove(card.back);
    final picked = (wrong.toList()..shuffle(rnd)).take(3);
    return List.unmodifiable([card.back, ...picked]..shuffle(rnd));
  }

  /// As palavras da rodada, na ordem em que aparecem.
  final List<Card> cards;
  final List<List<String>> _options;
  int _index = 0;

  /// Posição da palavra atual (0 na primeira).
  int get index => _index;
  int get total => cards.length;
  Card get current => cards[_index];
  bool get finished => _index >= cards.length;

  /// As opções de significado da palavra atual.
  List<String> get options => _options[_index];
}
