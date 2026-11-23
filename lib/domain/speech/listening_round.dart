import 'dart:math';

import '../../data/database.dart';

/// Estado de uma rodada de ouvir: quais cartões entram e em que ordem
/// (OUVIR-01, OUVIR-02, EDGE-05).
class ListeningRound {
  ListeningRound._(this.cards);

  /// Até [size] cartões dos [eligible], sem repetir: primeiro os que estão em
  /// [dueIds] (sorteados entre si), depois os outros sorteados (OUVIR-01,
  /// OUVIR-02); todos quando há menos (EDGE-05).
  factory ListeningRound.start(List<Card> eligible, Set<int> dueIds, {Random? random, int size = 10}) {
    final due = [for (final c in eligible) if (dueIds.contains(c.id)) c]..shuffle(random);
    final rest = [for (final c in eligible) if (!dueIds.contains(c.id)) c]..shuffle(random);
    return ListeningRound._(List.unmodifiable([...due, ...rest].take(size)));
  }

  /// As palavras da rodada, na ordem em que aparecem.
  final List<Card> cards;
  int _index = 0;

  /// Posição da palavra atual (0 na primeira).
  int get index => _index;
  int get total => cards.length;
  Card get current => cards[_index];
  bool get finished => _index >= cards.length;
}
