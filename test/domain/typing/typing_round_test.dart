import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/typing/typing_round.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cartão [id] com a frente "言葉[id]".
Card card(int id) => Card(
      id: id,
      deckId: 1,
      front: '言葉$id',
      back: 'significado $id',
      reading: 'ことば',
      createdAt: DateTime(2026),
      uuid: 'c$id',
      updatedAt: 0,
      updatedBy: '',
    );

List<Card> cards(int n) => [for (var i = 1; i <= n; i++) card(i)];

/// Todo cartão aceita ことば, e o 1 também aceita げんご.
Map<int, List<String>> readings(int n) => {
      for (var i = 1; i <= n; i++) i: i == 1 ? ['ことば', 'げんご'] : ['ことば'],
    };

List<int> ids(TypingRound round) => [for (final c in round.cards) c.id];

void main() {
  test('T04 até 10 cartões sem repetir', () {
    final eligible = cards(15);
    // O id 99 está na data, mas não é elegível: não entra.
    final round = TypingRound.start(eligible, {2, 5, 9, 99}, readings(15), random: Random(42));

    expect(round.total, 10);
    expect(ids(round).toSet(), hasLength(10));
    expect(eligible.map((c) => c.id), containsAll(ids(round)));
    expect(ids(round), isNot(contains(99)));
    expect(round.index, 0);
    expect(round.current, round.cards.first);
    expect(round.finished, isFalse);
  });

  test('DIG-03 na data primeiro e completa até 10', () {
    final eligible = cards(15);
    const due = {2, 5, 9};
    final round = TypingRound.start(eligible, due, readings(15), random: Random(42));

    expect(ids(round).take(3).toSet(), due);
    expect(ids(round).skip(3), hasLength(7));
    expect(ids(round).skip(3).toSet().intersection(due), isEmpty);

    // Sorteio entre os da data e entre os de fora, de todos os de fora.
    final orders = [
      for (var seed = 0; seed < 20; seed++)
        ids(TypingRound.start(eligible, due, readings(15), random: Random(seed))),
    ];
    expect(orders.map((o) => o.take(3).join(',')).toSet().length, greaterThan(1));
    expect(orders.map((o) => o.skip(3).join(',')).toSet().length, greaterThan(1));
    expect(orders.expand((o) => o.skip(3)).toSet(), {for (var i = 1; i <= 15; i++) i}.difference(due));

    // 12 na data: a rodada tem 10, todos da data.
    final manyDue = {for (var i = 1; i <= 12; i++) i};
    final full = TypingRound.start(eligible, manyDue, readings(15), random: Random(42));
    expect(full.total, 10);
    expect(manyDue, containsAll(ids(full)));
  });

  test('DIG-25 menos de 10 usa todos', () {
    final round = TypingRound.start(cards(4), {3}, readings(4), random: Random(1));
    expect(round.total, 4);
    expect(ids(round).first, 3);
    expect(ids(round).toSet(), {1, 2, 3, 4});
  });

  test('T04 conferir certo na data dá good', () {
    final round = TypingRound.start([card(1)], {1}, readings(1));
    final a = round.check('kotoba')!;
    expect(a.correct, isTrue);
    expect(a.typed, 'kotoba');
    expect(a.readings, ['ことば', 'げんご']);
    expect(a.grade, Grade.good);
    expect(round.currentAnswer, same(a));
  });

  test('T04 qualquer leitura aceita vale', () {
    final round = TypingRound.start([card(1)], {}, readings(1));
    expect(round.answersFor(card(1)), ['ことば', 'げんご']);
    expect(round.check('gengo')!.correct, isTrue);
  });

  test('T04 conferir errado na data dá again', () {
    final round = TypingRound.start([card(1)], {1}, readings(1));
    final a = round.check('kotob')!;
    expect(a.correct, isFalse);
    expect(a.typed, 'kotob');
    expect(a.grade, Grade.again);
  });

  test('T04 fora da data não dá nota', () {
    final right = TypingRound.start([card(1)], {}, readings(1)).check('ことば')!;
    expect(right.correct, isTrue);
    expect(right.grade, isNull);
    final wrong = TypingRound.start([card(1)], {}, readings(1)).check('kyou')!;
    expect(wrong.correct, isFalse);
    expect(wrong.grade, isNull);
  });

  test('T04 giveUp conta como erro', () {
    final due = TypingRound.start([card(1)], {1}, readings(1));
    final a = due.giveUp();
    expect(a.correct, isFalse);
    expect(a.typed, '');
    expect(a.readings, ['ことば', 'げんご']);
    expect(a.grade, Grade.again);
    expect(TypingRound.start([card(1)], {}, readings(1)).giveUp().grade, isNull);
  });

  test('T04 texto vazio e segunda resposta são ignorados', () {
    final round = TypingRound.start([card(1)], {1}, readings(1));
    expect(round.check(''), isNull);
    expect(round.check('   '), isNull);
    expect(round.currentAnswer, isNull);
    final first = round.check('kyou')!;
    expect(round.check('kotoba'), isNull);
    expect(round.giveUp(), same(first));
    expect(round.currentAnswer!.correct, isFalse);
  });

  test('T04 next só avança depois de responder', () {
    final round = TypingRound.start(cards(2), {}, readings(2), random: Random(3));
    final first = round.current;
    round.next();
    expect(round.index, 0);
    expect(round.current, first);
    round.check('kotoba');
    round.next();
    expect(round.index, 1);
    expect(round.currentAnswer, isNull);
    round.giveUp();
    round.next();
    expect(round.finished, isTrue);
    expect(round.currentAnswer, isNull);
  });

  test('T04 acertos e erradas no fim', () {
    final round = TypingRound.start(cards(3), {}, readings(3), random: Random(5));
    final order = [...round.cards];
    round.check('kotoba');
    round.next();
    round.check('kyou');
    round.next();
    round.giveUp();
    round.next();
    expect(round.finished, isTrue);
    expect(round.correctCount, 1);
    expect(round.wrongCards, [order[1], order[2]]);
  });
}
