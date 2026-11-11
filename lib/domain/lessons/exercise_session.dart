import 'dart:math';

import 'lesson_file.dart';

/// Uma pergunta do exercício: a palavra e as opções de tradução (EXE-01).
class ExerciseQuestion {
  const ExerciseQuestion(this.word, this.options);

  final LessonWord word;

  /// Até 4 traduções distintas, a certa entre elas, em ordem aleatória.
  final List<String> options;

  String get correctOption => word.translation;
}

/// A resposta dada a uma pergunta (EXE-03, EXE-04).
class ExerciseAnswer {
  const ExerciseAnswer({required this.word, required this.chosen, required this.correct});

  final LessonWord word;
  final String chosen;
  final bool correct;

  /// A opção certa, que a tela mostra quando a escolhida está errada.
  String get correctOption => word.translation;
}

/// Exercício de escolher a tradução: EXE-01 a EXE-06.
class ExerciseSession {
  /// Pergunta cada palavra de [words] uma vez, em ordem aleatória por [random].
  ExerciseSession(List<LessonWord> words, {Random? random}) {
    if (words.isEmpty) throw ArgumentError.value(words, 'words', 'a lição não tem palavras');
    final rnd = random ?? Random();
    final order = [...words]..shuffle(rnd);
    _questions = [for (final w in order) ExerciseQuestion(w, _optionsFor(w, words, rnd))];
  }

  late final List<ExerciseQuestion> _questions;
  final _answers = <ExerciseAnswer>[];

  /// As perguntas na ordem em que são feitas.
  List<ExerciseQuestion> get questions => List.unmodifiable(_questions);

  /// As respostas dadas, na ordem das perguntas.
  List<ExerciseAnswer> get answers => List.unmodifiable(_answers);

  ExerciseQuestion? get current => finished ? null : _questions[_answers.length];
  bool get finished => _answers.length == _questions.length;
  int get correctCount => _answers.where((a) => a.correct).length;
  int get wrongCount => _answers.where((a) => !a.correct).length;

  /// Responde a pergunta atual com [option] e passa para a próxima.
  ExerciseAnswer answer(String option) {
    final question = current;
    if (question == null) throw StateError('o exercício já terminou');
    final result = ExerciseAnswer(word: question.word, chosen: option, correct: option == question.correctOption);
    _answers.add(result);
    return result;
  }

  /// A certa e até 3 erradas tiradas das outras palavras, sem repetir (EXE-02, EXE-06).
  static List<String> _optionsFor(LessonWord word, List<LessonWord> words, Random rnd) {
    final wrong = {for (final w in words) w.translation}..remove(word.translation);
    final picked = (wrong.toList()..shuffle(rnd)).take(3);
    return [word.translation, ...picked]..shuffle(rnd);
  }
}
