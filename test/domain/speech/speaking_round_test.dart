import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/speech/speaking_round.dart';
import 'package:flutter_test/flutter_test.dart';

Card card(int id, {String front = 'せんせい', String? reading}) =>
    Card(id: id, deckId: 1, front: front, back: 'x', reading: reading, createdAt: DateTime(2026));

List<Card> cards(int n) => [for (var i = 1; i <= n; i++) card(i)];

void main() {
  test('FALA-03 rodada sorteia 10 cartões distintos', () {
    final eligible = cards(25);
    final round = SpeakingRound.start(eligible, random: Random(42));
    final ids = round.cards.map((c) => c.id).toList();
    expect(ids, [11, 1, 15, 22, 20, 3, 14, 18, 25, 21]);
    expect(ids.toSet(), hasLength(10));
    expect(eligible.map((c) => c.id), containsAll(ids));
    // Outra semente, outro sorteio.
    expect(SpeakingRound.start(eligible, random: Random(7)).cards.map((c) => c.id), isNot(ids));
  });

  test('FALA-04 rodada com menos de 10 usa todos', () {
    for (final n in [1, 9]) {
      final eligible = cards(n);
      final round = SpeakingRound.start(eligible, random: Random(42));
      expect(round.cards, hasLength(n));
      expect(round.cards.map((c) => c.id), unorderedEquals(eligible.map((c) => c.id)));
    }
  });
}
