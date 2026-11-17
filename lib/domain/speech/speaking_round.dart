import 'dart:math';

import '../../data/database.dart';

/// Estado de uma rodada de fala (FALA-03, FALA-04).
class SpeakingRound {
  SpeakingRound._(this.cards);

  /// [size] cartões distintos sorteados com [random] entre os [eligible], ou
  /// todos quando há menos (FALA-03, FALA-04).
  factory SpeakingRound.start(List<Card> eligible, {Random? random, int size = 10}) =>
      SpeakingRound._(List.unmodifiable(([...eligible]..shuffle(random)).take(size)));

  /// As palavras da rodada, na ordem em que aparecem.
  final List<Card> cards;
}
