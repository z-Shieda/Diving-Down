import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/review_session.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:flutter_test/flutter_test.dart';

Card card(int id) => Card(
      id: id,
      deckId: 1,
      front: 'frente $id',
      back: 'verso $id',
      reading: null,
      createdAt: DateTime(2026, 11, 9),
    );

void main() {
  final threeCards = [card(1), card(2), card(3)];

  test('REV-01 deck vazio não inicia revisão', () {
    expect(
      () => ReviewSession(const []),
      throwsA(isA<RuleError>().having((e) => e.code, 'code', RuleCode.deckEmpty)),
    );
  });

  test('REV-02 fila tem todos os cartões embaralhados', () {
    final cards = [for (var i = 1; i <= 10; i++) card(i)];
    final expected = [...cards]..shuffle(Random(7));

    final session = ReviewSession(cards, random: Random(7));

    expect(session.queue.map((c) => c.id), expected.map((c) => c.id));
    expect(session.queue.map((c) => c.id).toSet(), {for (var i = 1; i <= 10; i++) i});
    expect(session.queue, hasLength(10));
    // A ordem vem do embaralhamento, não da ordem de entrada.
    expect(session.queue.map((c) => c.id), isNot([for (var i = 1; i <= 10; i++) i]));
    // A lista recebida não é alterada.
    expect(cards.map((c) => c.id), [for (var i = 1; i <= 10; i++) i]);
  });

  test('REV-03 errei manda o cartão para o fim', () {
    final session = ReviewSession(threeCards, random: Random(1));
    final [a, b, c] = session.queue.toList();

    expect(session.current, a);
    session.answer(correct: false);

    expect(session.queue, [b, c, a]);
    expect(session.current, b);
    expect(session.finished, isFalse);
  });

  test('REV-04 acertei tira o cartão da fila', () {
    final session = ReviewSession(threeCards, random: Random(1));
    final [a, b, c] = session.queue.toList();

    session.answer(correct: true);

    expect(session.queue, [b, c]);
    expect(session.queue, isNot(contains(a)));
    expect(session.current, b);
  });

  test('REV-06 fim da sessão mostra placar', () {
    final session = ReviewSession(threeCards, random: Random(3));
    final wrong = session.current;

    session.answer(correct: false); // errei o primeiro
    session.answer(correct: true);
    session.answer(correct: true);
    expect(session.finished, isFalse);
    expect(session.current, wrong); // o errado volta antes do fim

    session.answer(correct: true);

    expect(session.finished, isTrue);
    expect(session.queue, isEmpty);
    expect(session.current, isNull);
    expect(session.correctCount, 3);
    expect(session.wrongCount, 1);
  });
}
