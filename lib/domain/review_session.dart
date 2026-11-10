import 'dart:collection';
import 'dart:math';

import '../data/database.dart';
import 'rule_error.dart';

/// Fila de uma sessão de revisão: REV-01 a REV-04 e REV-06.
class ReviewSession {
  /// Embaralha [cards] com [random] (REV-02). Lança [RuleCode.deckEmpty] sem cartões (REV-01).
  ReviewSession(List<Card> cards, {Random? random}) {
    if (cards.isEmpty) throw const RuleError(RuleCode.deckEmpty);
    _queue.addAll([...cards]..shuffle(random));
  }

  final _queue = ListQueue<Card>();
  int _correct = 0;
  int _wrong = 0;

  List<Card> get queue => List.unmodifiable(_queue);
  Card? get current => _queue.isEmpty ? null : _queue.first;
  bool get finished => _queue.isEmpty;
  int get correctCount => _correct;
  int get wrongCount => _wrong;

  /// Errei manda o cartão para o fim (ANS-02); as outras respostas o tiram da fila (ANS-03).
  void answer(Grade grade) {
    final card = _queue.removeFirst();
    if (grade == Grade.again) {
      _wrong++;
      _queue.addLast(card);
    } else {
      _correct++;
    }
  }
}
