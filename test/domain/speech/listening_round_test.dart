import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/speech/listening_round.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cartão [id] com o verso "significado [id]", salvo quando [back] vem.
Card card(int id, {String? back}) => Card(
      id: id,
      deckId: 1,
      front: '言葉$id',
      back: back ?? 'significado $id',
      reading: 'ことば$id',
      createdAt: DateTime(2026),
    );

List<Card> cards(int n) => [for (var i = 1; i <= n; i++) card(i)];

List<int> ids(ListeningRound round) => [for (final c in round.cards) c.id];

void main() {
  test('OUVIR-01 rodada com até 10 cartões sem repetir', () {
    final eligible = cards(15);
    // O id 99 está na data, mas não é elegível: não entra.
    final round = ListeningRound.start(eligible, {2, 5, 9, 99}, random: Random(42));

    expect(round.total, 10);
    expect(ids(round), hasLength(10));
    expect(ids(round).toSet(), hasLength(10));
    expect(eligible.map((c) => c.id), containsAll(ids(round)));
    expect(ids(round), isNot(contains(99)));
    expect(round.index, 0);
    expect(round.current, round.cards.first);
    expect(round.finished, isFalse);
  });

  test('OUVIR-02 cartões na data primeiro e completa até 10', () {
    final eligible = cards(15);
    const due = {2, 5, 9};
    final round = ListeningRound.start(eligible, due, random: Random(42));

    // Os 3 da data nas primeiras posições, depois 7 de fora da data.
    expect(ids(round).take(3).toSet(), due);
    expect(ids(round).skip(3), hasLength(7));
    expect(ids(round).skip(3).toSet().intersection(due), isEmpty);

    // Os da data são sorteados entre si, e os de fora também.
    final orders = [
      for (var seed = 0; seed < 20; seed++) ids(ListeningRound.start(eligible, due, random: Random(seed))),
    ];
    expect(orders.map((o) => o.take(3).join(',')).toSet().length, greaterThan(1));
    expect(orders.map((o) => o.skip(3).join(',')).toSet().length, greaterThan(1));
    // Os de fora da data saem de todos os elegíveis fora da data, não só dos primeiros.
    expect(orders.expand((o) => o.skip(3)).toSet(), {for (var i = 1; i <= 15; i++) i}.difference(due));

    // 12 na data: a rodada tem 10, todos da data.
    final manyDue = {for (var i = 1; i <= 12; i++) i};
    final full = ListeningRound.start(eligible, manyDue, random: Random(42));
    expect(full.total, 10);
    expect(manyDue, containsAll(ids(full)));
    expect(ids(full).toSet(), hasLength(10));

    // Nenhum na data: 10 sorteados entre os elegíveis.
    expect(ListeningRound.start(eligible, const {}, random: Random(42)).total, 10);
  });

  test('EDGE-05 menos de 10 usa todos', () {
    for (final n in [2, 6, 9]) {
      final eligible = cards(n);
      final round = ListeningRound.start(eligible, {1}, random: Random(42));
      expect(round.total, n);
      expect(ids(round), unorderedEquals(eligible.map((c) => c.id)));
      expect(ids(round).first, 1); // o da data primeiro
    }
  });
}
