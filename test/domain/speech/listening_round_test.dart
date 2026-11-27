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
      uuid: 'c$id',
      updatedAt: 0,
      updatedBy: '',
    );

List<Card> cards(int n) => [for (var i = 1; i <= n; i++) card(i)];

List<int> ids(ListeningRound round) => [for (final c in round.cards) c.id];

void main() {
  test('OUVIR-01 regra: até 10 cartões sem repetir', () {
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

  test('OUVIR-02 regra: data antes dos outros, no máximo 10', () {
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

  test('OUVIR-07 quatro opções com o verso certo', () {
    final eligible = cards(15);
    final backs = {for (final c in eligible) c.back};
    for (var seed = 0; seed < 20; seed++) {
      final round = ListeningRound.start(eligible, {1, 2}, random: Random(seed));
      final options = round.options;
      expect(options, hasLength(4));
      expect(options.toSet(), hasLength(4)); // 4 versos diferentes
      expect(options, contains(round.current.back));
      expect(backs, containsAll(options)); // versos de cartões do deck
    }

    // Ordem sorteada: a certa não fica sempre no mesmo lugar.
    final positions = {
      for (var seed = 0; seed < 20; seed++)
        for (final r in [ListeningRound.start(eligible, const {}, random: Random(seed))])
          r.options.indexOf(r.current.back),
    };
    expect(positions.length, greaterThan(1));

    // As erradas vêm dos outros elegíveis do deck, não só dos 10 da rodada.
    final outside = <String>{};
    for (var seed = 0; seed < 20; seed++) {
      final r = ListeningRound.start(eligible, const {}, random: Random(seed));
      final inRound = {for (final c in r.cards) c.back};
      outside.addAll(r.options.where((o) => !inRound.contains(o)));
    }
    expect(outside, isNotEmpty);

    // Verso repetido em outro cartão não vira opção duplicada nem segunda certa.
    final twins = [card(1, back: 'gato'), card(2, back: 'gato'), card(3), card(4), card(5), card(6)];
    final currents = <int>{};
    for (var seed = 0; seed < 30; seed++) {
      final r = ListeningRound.start(twins, const {}, random: Random(seed));
      currents.add(r.current.id);
      expect(r.options, hasLength(4));
      expect(r.options.toSet(), hasLength(4));
      expect(r.options.where((o) => o == r.current.back), hasLength(1));
    }
    expect(currents, containsAll([1, 2])); // os gêmeos foram a palavra atual
  });

  test('EDGE-02 menos de 4 versos mostra os que existem', () {
    // 3 versos diferentes em 5 cartões → 3 opções.
    final three = [card(1, back: 'a'), card(2, back: 'b'), card(3, back: 'c'), card(4, back: 'a'), card(5, back: 'b')];
    for (var seed = 0; seed < 10; seed++) {
      expect(ListeningRound.start(three, const {}, random: Random(seed)).options, unorderedEquals(['a', 'b', 'c']));
    }

    // 2 versos diferentes → 2 opções.
    final two = [card(1, back: 'a'), card(2, back: 'b'), card(3, back: 'a')];
    for (var seed = 0; seed < 10; seed++) {
      expect(ListeningRound.start(two, const {}, random: Random(seed)).options, unorderedEquals(['a', 'b']));
    }
    expect(ListeningRound.hasEnoughMeanings(two), isTrue);
  });

  test('EDGE-03 regra: um só verso não basta', () {
    expect(ListeningRound.hasEnoughMeanings([card(1, back: 'a'), card(2, back: 'a'), card(3, back: 'a')]), isFalse);
    expect(ListeningRound.hasEnoughMeanings([card(1)]), isFalse);
    expect(ListeningRound.hasEnoughMeanings(const []), isFalse);
    expect(ListeningRound.hasEnoughMeanings([card(1, back: 'a'), card(2, back: 'b')]), isTrue);
  });

  String wrongOf(ListeningRound r) => r.options.firstWhere((o) => o != r.current.back);

  test('OUVIR-13 regra: acerto na data dá good', () {
    final round = ListeningRound.start(cards(6), {3}, random: Random(42));
    expect(round.current.id, 3);
    final answer = round.answer('significado 3')!;
    expect(answer.correct, isTrue);
    expect(answer.chosen, 'significado 3');
    expect(answer.correctOption, 'significado 3');
    expect(answer.grade, Grade.good);
    expect(round.currentAnswer, same(answer));
  });

  test('OUVIR-14 regra: erro na data dá again', () {
    final round = ListeningRound.start(cards(6), {3}, random: Random(42));
    final wrong = wrongOf(round);
    final answer = round.answer(wrong)!;
    expect(answer.correct, isFalse);
    expect(answer.chosen, wrong);
    expect(answer.correctOption, 'significado 3');
    expect(answer.grade, Grade.again);
  });

  test('OUVIR-15 regra: fora da data não dá nota', () {
    final round = ListeningRound.start(cards(6), {3}, random: Random(42));
    round.answer(round.current.back);
    round.next();
    expect(round.current.id, isNot(3));
    final right = round.answer(round.current.back)!;
    expect(right.correct, isTrue);
    expect(right.grade, isNull);
    round.next();
    final wrong = round.answer(wrongOf(round))!;
    expect(wrong.correct, isFalse);
    expect(wrong.grade, isNull);
  });

  test('OUVIR-10 regra: segunda resposta é ignorada', () {
    final round = ListeningRound.start(cards(6), {3}, random: Random(42));
    final first = round.answer(wrongOf(round))!;
    expect(round.answer(round.current.back), isNull);
    expect(round.answer(wrongOf(round)), isNull);
    expect(round.currentAnswer, same(first));
    expect(round.correctCount, 0);
    expect(round.wrongCards.map((c) => c.id), [3]);
  });

  test('OUVIR-11 regra: next só avança depois de responder', () {
    final round = ListeningRound.start(cards(3), const {}, random: Random(42));
    final first = round.current;
    round.next(); // sem resposta: não avança
    expect(round.index, 0);
    expect(round.current, first);
    expect(round.currentAnswer, isNull);

    round.answer(round.current.back);
    round.next();
    expect(round.index, 1);
    expect(round.current, round.cards[1]);
    expect(round.currentAnswer, isNull); // a nova palavra ainda sem resposta
    expect(round.options, contains(round.current.back));
  });

  test('OUVIR-12 regra: acertos e erradas no fim', () {
    final round = ListeningRound.start(cards(3), const {}, random: Random(42));
    final missed = round.cards[1];
    round.answer(round.current.back);
    round.next();
    round.answer(wrongOf(round));
    round.next();
    round.answer(round.current.back);
    expect(round.finished, isFalse);
    round.next();

    expect(round.finished, isTrue);
    expect(round.index, 3);
    expect(round.total, 3);
    expect(round.correctCount, 2);
    expect(round.wrongCards, [missed]);
    expect(round.currentAnswer, isNull);
    expect(round.answer('significado 1'), isNull); // depois do fim, nada muda
    round.next();
    expect(round.index, 3);
    expect(round.correctCount, 2);
  });
}
