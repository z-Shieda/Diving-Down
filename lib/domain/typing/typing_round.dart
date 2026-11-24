import 'dart:math';

import '../../data/database.dart';
import 'reading_answers.dart';

/// A resposta de uma palavra da rodada de digitar.
class TypingAnswer {
  const TypingAnswer({required this.correct, required this.typed, required this.readings, this.grade});

  final bool correct;

  /// O que foi digitado; vazio quando o usuário tocou "Não sei".
  final String typed;

  /// As leituras aceitas do cartão, em hiragana.
  final List<String> readings;

  /// `good`/`again` só para cartão na data; `null` é treino e não grava
  /// (DIG-16 a DIG-18).
  final Grade? grade;
}

/// Estado de uma rodada de digitar: quais cartões entram e em que ordem
/// (DIG-01, DIG-03, DIG-25), a conferência (DIG-07, DIG-11), a nota da
/// agenda (DIG-16, DIG-17) e o resultado (DIG-13, DIG-14).
class TypingRound {
  TypingRound._(this.cards, this._readings, this._dueIds) : _answers = List.filled(cards.length, null);

  /// Até [size] cartões dos [eligible], sem repetir: primeiro os que estão em
  /// [dueIds] (sorteados entre si), depois os outros sorteados; todos quando
  /// há menos. [answers] dá as leituras aceitas de cada cartão pelo id.
  factory TypingRound.start(
    List<Card> eligible,
    Set<int> dueIds,
    Map<int, List<String>> answers, {
    Random? random,
    int size = 10,
  }) {
    final rnd = random ?? Random();
    final due = [for (final c in eligible) if (dueIds.contains(c.id)) c]..shuffle(rnd);
    final rest = [for (final c in eligible) if (!dueIds.contains(c.id)) c]..shuffle(rnd);
    final picked = List<Card>.unmodifiable([...due, ...rest].take(size));
    return TypingRound._(picked, {for (final c in picked) c.id: List.unmodifiable(answers[c.id] ?? const [])},
        {...dueIds});
  }

  /// As palavras da rodada, na ordem em que aparecem.
  final List<Card> cards;
  final Map<int, List<String>> _readings;
  final Set<int> _dueIds;
  final List<TypingAnswer?> _answers;
  int _index = 0;

  /// Posição da palavra atual (0 na primeira).
  int get index => _index;
  int get total => cards.length;
  Card get current => cards[_index];
  bool get finished => _index >= cards.length;

  /// As leituras aceitas de [card].
  List<String> answersFor(Card card) => _readings[card.id] ?? const [];

  /// A resposta da palavra atual, ou `null` se ainda não respondeu.
  TypingAnswer? get currentAnswer => finished ? null : _answers[_index];

  /// Confere [typed] com as leituras da palavra atual (DIG-07). `null` quando
  /// já respondeu ou o texto está vazio (DIG-12).
  TypingAnswer? check(String typed) {
    if (finished || _answers[_index] != null || typed.trim().isEmpty) return null;
    return _record(typed, ReadingAnswers.matches(typed, answersFor(current)));
  }

  /// "Não sei": a palavra atual conta como errada (DIG-11). Se já respondeu,
  /// devolve a resposta dada.
  TypingAnswer giveUp() => currentAnswer ?? _record('', false);

  TypingAnswer _record(String typed, bool correct) {
    final card = current;
    return _answers[_index] = TypingAnswer(
      correct: correct,
      typed: typed,
      readings: answersFor(card),
      grade: _dueIds.contains(card.id) ? (correct ? Grade.good : Grade.again) : null,
    );
  }

  /// Vai para a palavra seguinte, só depois de responder (DIG-13).
  void next() {
    if (currentAnswer != null) _index++;
  }

  /// Quantas palavras foram acertadas (DIG-14).
  int get correctCount => _answers.where((a) => a != null && a.correct).length;

  /// As palavras erradas, na ordem da rodada (DIG-14).
  List<Card> get wrongCards => [
        for (var i = 0; i < cards.length; i++)
          if (_answers[i] case final a? when !a.correct) cards[i],
      ];
}
