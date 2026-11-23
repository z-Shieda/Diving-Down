import 'dart:math';

import '../../data/database.dart';

/// A resposta de uma palavra da rodada de ouvir.
class ListeningAnswer {
  const ListeningAnswer({required this.correct, required this.chosen, required this.correctOption, this.grade});

  final bool correct;

  /// A opção tocada.
  final String chosen;

  /// O verso do cartão.
  final String correctOption;

  /// `good`/`again` só para cartão na data; `null` é treino e não grava
  /// (OUVIR-13 a OUVIR-15).
  final Grade? grade;
}

/// Estado de uma rodada de ouvir: quais cartões entram e em que ordem
/// (OUVIR-01, OUVIR-02, EDGE-05), as opções de cada palavra (OUVIR-07, EDGE-02),
/// a resposta e o resultado (OUVIR-10 a OUVIR-15).
class ListeningRound {
  ListeningRound._(this.cards, this._options, this._dueIds) : _answers = List.filled(cards.length, null);

  /// Até [size] cartões dos [eligible], sem repetir: primeiro os que estão em
  /// [dueIds] (sorteados entre si), depois os outros sorteados (OUVIR-01,
  /// OUVIR-02); todos quando há menos (EDGE-05).
  factory ListeningRound.start(List<Card> eligible, Set<int> dueIds, {Random? random, int size = 10}) {
    final rnd = random ?? Random();
    final due = [for (final c in eligible) if (dueIds.contains(c.id)) c]..shuffle(rnd);
    final rest = [for (final c in eligible) if (!dueIds.contains(c.id)) c]..shuffle(rnd);
    final picked = List<Card>.unmodifiable([...due, ...rest].take(size));
    return ListeningRound._(picked, [for (final c in picked) _optionsFor(c, eligible, rnd)], {...dueIds});
  }

  /// EDGE-03: pelo menos 2 versos diferentes entre os elegíveis.
  static bool hasEnoughMeanings(List<Card> eligible) => {for (final c in eligible) c.back}.length >= 2;

  /// O verso certo e até 3 versos diferentes dos outros elegíveis, em ordem
  /// sorteada (OUVIR-07); menos quando o deck não tem (EDGE-02).
  static List<String> _optionsFor(Card card, List<Card> eligible, Random rnd) {
    final wrong = {for (final c in eligible) c.back}..remove(card.back);
    final picked = (wrong.toList()..shuffle(rnd)).take(3);
    return List.unmodifiable([card.back, ...picked]..shuffle(rnd));
  }

  /// As palavras da rodada, na ordem em que aparecem.
  final List<Card> cards;
  final List<List<String>> _options;
  final Set<int> _dueIds;
  final List<ListeningAnswer?> _answers;
  int _index = 0;

  /// Posição da palavra atual (0 na primeira).
  int get index => _index;
  int get total => cards.length;
  Card get current => cards[_index];
  bool get finished => _index >= cards.length;

  /// As opções de significado da palavra atual.
  List<String> get options => _options[_index];

  /// A resposta da palavra atual, ou `null` se ainda não respondeu.
  ListeningAnswer? get currentAnswer => finished ? null : _answers[_index];

  /// Marca a resposta da palavra atual; `null` se ela já foi respondida
  /// (OUVIR-10). Cartão na data recebe `good` ou `again` (OUVIR-13, OUVIR-14);
  /// os outros, nenhuma nota (OUVIR-15).
  ListeningAnswer? answer(String option) {
    if (finished || _answers[_index] != null) return null;
    final card = current;
    final correct = option == card.back;
    final due = _dueIds.contains(card.id);
    return _answers[_index] = ListeningAnswer(
      correct: correct,
      chosen: option,
      correctOption: card.back,
      grade: due ? (correct ? Grade.good : Grade.again) : null,
    );
  }

  /// Vai para a palavra seguinte, só depois de responder (OUVIR-11).
  void next() {
    if (currentAnswer != null) _index++;
  }

  /// Quantas palavras foram acertadas (OUVIR-12).
  int get correctCount => _answers.where((a) => a != null && a.correct).length;

  /// As palavras erradas, na ordem da rodada (OUVIR-12).
  List<Card> get wrongCards => [
        for (var i = 0; i < cards.length; i++)
          if (_answers[i] case final a? when !a.correct) cards[i],
      ];
}
