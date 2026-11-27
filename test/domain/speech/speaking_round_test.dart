import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/speech/speaking_round.dart';
import 'package:flutter_test/flutter_test.dart';

Card card(int id, {String front = 'せんせい', String? reading}) =>
    Card(id: id, deckId: 1, front: front, back: 'x', reading: reading, createdAt: DateTime(2026),
        uuid: 'c$id', updatedAt: 0, updatedBy: '');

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

  // Alvo de 10 kana: cada kana a menos tira 10 pontos.
  const ten = 'あいうえおかきくけこ';
  SpeakingRound tenRound(int n) =>
      SpeakingRound.start([for (var i = 1; i <= n; i++) card(i, front: ten)], random: Random(1));

  test('FALA-12 permite até 3 tentativas por palavra', () {
    final round = tenRound(1);
    expect(round.canTry, isTrue);
    expect(round.recordAttempt(['あいうえ']), 40);
    expect(round.canTry, isTrue);
    expect(round.recordAttempt(['あいうえおか']), 60);
    expect(round.canTry, isTrue);
  });

  test('FALA-13 terceira tentativa encerra a palavra', () {
    final round = tenRound(1);
    round.recordAttempt(['あいうえ']);
    round.recordAttempt(['あいうえ']);
    expect(round.recordAttempt(['あいうえおか']), 60);
    expect(round.canTry, isFalse);
    expect(round.recordAttempt([ten]), isNull);
    // A tentativa recusada não muda a melhor %.
    expect(round.best, 60);
  });

  test('FALA-14 vale a maior porcentagem da palavra', () {
    final round = tenRound(1);
    expect(round.best, isNull);
    expect(round.recordAttempt(['あいうえ']), 40);
    expect(round.recordAttempt(['あいうえおかきくけ']), 90);
    expect(round.recordAttempt(['あいうえおか']), 60);
    expect(round.best, 90);
    expect(round.results, [90]);
  });

  test('FALA-15 próxima segue com ou sem tentativa', () {
    final round = tenRound(3);
    final order = round.cards;
    expect(round.index, 0);
    expect(round.current, order[0]);
    // Sem tentativa.
    round.next();
    expect(round.index, 1);
    expect(round.current, order[1]);
    expect(round.canTry, isTrue);
    expect(round.best, isNull);
    // Com tentativa.
    round.recordAttempt(['あいうえ']);
    round.next();
    expect(round.current, order[2]);
    expect(round.best, isNull);
    expect(round.finished, isFalse);
    round.next();
    expect(round.finished, isTrue);
    expect(round.canTry, isFalse);
  });

  test('FALA-16 média das palavras com tentativa', () {
    final round = SpeakingRound.start(
      [card(1, front: '先生', reading: 'せんせい'), card(2, front: ten), card(3, front: ten)],
      random: Random(0),
    );
    // A semente 0 sorteia 3, 2, 1: as duas de 10 kana e depois 先生.
    expect(round.cards.map((c) => c.id), [3, 2, 1]);
    expect(round.recordAttempt(['あいうえおかきくけ']), 90);
    round.next();
    round.next();
    expect(round.current.front, '先生');
    expect(round.recordAttempt(['せんせ']), 75);
    round.next();
    expect(round.finished, isTrue);
    expect(round.results, [90, null, 75]);
    expect(round.average, 83);
  });

  test('FALA-17 todas puladas sem média', () {
    final round = tenRound(3);
    round
      ..next()
      ..next()
      ..next();
    expect(round.finished, isTrue);
    expect(round.results, [null, null, null]);
    expect(round.average, isNull);
  });
}
