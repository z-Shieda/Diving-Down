import 'dart:math';

import '../../data/database.dart';
import '../catalog/catalog.dart';
import 'pronunciation_score.dart';

/// Estado de uma rodada de fala: sorteio, tentativas, melhor % e média
/// (FALA-03, FALA-04, FALA-12 a FALA-17). Nada é gravado (FALA-18).
class SpeakingRound {
  SpeakingRound._(this.cards, this._kanji)
      : _attempts = List.filled(cards.length, 0),
        _best = List.filled(cards.length, null);

  /// [size] cartões distintos sorteados com [random] entre os [eligible], ou
  /// todos quando há menos (FALA-03, FALA-04). [kanji] são os kanji do
  /// catálogo pelo caractere, para os textos-alvo (FALA-10).
  factory SpeakingRound.start(
    List<Card> eligible, {
    Random? random,
    int size = 10,
    Map<String, KanjiEntry> kanji = const {},
  }) =>
      SpeakingRound._(List.unmodifiable(([...eligible]..shuffle(random)).take(size)), kanji);

  static const maxAttempts = 3;

  /// As palavras da rodada, na ordem em que aparecem.
  final List<Card> cards;
  final Map<String, KanjiEntry> _kanji;
  final List<int> _attempts;
  final List<int?> _best;
  int _index = 0;

  /// Posição da palavra atual (0 na primeira).
  int get index => _index;
  Card get current => cards[_index];
  bool get finished => _index >= cards.length;

  /// Menos de 3 tentativas nesta palavra (FALA-12, FALA-13).
  bool get canTry => !finished && _attempts[_index] < maxAttempts;

  /// A maior % da palavra atual, ou `null` sem tentativa (FALA-14).
  int? get best => _best[_index];

  /// Conta uma tentativa e devolve a %; `null` quando a palavra já usou as 3
  /// (FALA-13).
  int? recordAttempt(List<String> heard) {
    if (!canTry) return null;
    final card = current;
    final pct = PronunciationScore.score(heard, PronunciationScore.targetsFor(card, _kanji[card.front]));
    _attempts[_index]++;
    final prev = _best[_index];
    if (prev == null || pct > prev) _best[_index] = pct;
    return pct;
  }

  /// Vai para a palavra seguinte, com ou sem tentativa (FALA-15).
  void next() {
    if (!finished) _index++;
  }

  /// A % de cada palavra, `null` nas puladas (FALA-16).
  List<int?> get results => List.unmodifiable(_best);

  /// Média arredondada das palavras com tentativa; `null` se todas foram
  /// puladas (FALA-16, FALA-17).
  int? get average {
    final done = _best.whereType<int>().toList();
    if (done.isEmpty) return null;
    return (done.reduce((a, b) => a + b) / done.length).round();
  }
}
