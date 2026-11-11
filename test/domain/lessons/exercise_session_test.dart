import 'dart:math';

import 'package:diving_down/domain/lessons/exercise_session.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:flutter_test/flutter_test.dart';

LessonWord word(int i, [String? translation]) =>
    LessonWord(writing: 'w$i', kana: 'k$i', translation: translation ?? 't$i');

void main() {
  final tenWords = [for (var i = 1; i <= 10; i++) word(i)];

  test('EXE-01 exercício pergunta cada palavra uma vez', () {
    final session = ExerciseSession(tenWords, random: Random(7));

    // Ordem exata da semente 7, diferente da ordem da lição.
    expect(session.questions.map((q) => q.word.writing), ['w6', 'w2', 'w5', 'w8', 'w4', 'w10', 'w3', 'w7', 'w9', 'w1']);
    // Outra semente, outra ordem: a ordem vem do embaralhamento.
    expect(ExerciseSession(tenWords, random: Random(8)).questions.map((q) => q.word.writing),
        ['w4', 'w1', 'w9', 'w7', 'w10', 'w3', 'w6', 'w2', 'w8', 'w5']);
    // Cada palavra uma vez.
    expect(session.questions.map((q) => q.word.writing).toSet(), {for (var i = 1; i <= 10; i++) 'w$i'});
    expect(session.questions, hasLength(10));
    for (final q in session.questions) {
      expect(q.options, hasLength(4));
      expect(q.options, contains(q.word.translation));
    }
    // A lista recebida não é alterada.
    expect(tenWords.map((w) => w.writing), [for (var i = 1; i <= 10; i++) 'w$i']);
    // A primeira pergunta é a primeira da ordem.
    expect(session.current!.word.writing, 'w6');
  });

  test('EXE-02 opções erradas vêm da lição', () {
    final session = ExerciseSession(tenWords, random: Random(7));
    final lessonTranslations = {for (final w in tenWords) w.translation};

    expect(session.questions.first.options, ['t5', 't8', 't3', 't6']);
    for (final q in session.questions) {
      final wrong = q.options.where((o) => o != q.word.translation).toList();
      expect(wrong, hasLength(3));
      expect(q.options.toSet(), hasLength(4), reason: 'sem repetir opção');
      expect(lessonTranslations.containsAll(wrong), isTrue);
    }
  });

  test('EXE-02 tradução repetida na lição não repete opção', () {
    // w2 e w3 têm a mesma tradução que w1; w4 e w5 a mesma entre si.
    final words = [word(1, 'a'), word(2, 'a'), word(3, 'a'), word(4, 'b'), word(5, 'b'), word(6, 'c'), word(7, 'd')];
    for (var seed = 0; seed < 20; seed++) {
      final session = ExerciseSession(words, random: Random(seed));
      for (final q in session.questions) {
        expect(q.options.toSet(), hasLength(q.options.length), reason: 'semente $seed');
        expect(q.options.where((o) => o == q.word.translation), hasLength(1));
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), {'a', 'b', 'c', 'd'});
      }
    }
  });

  test('EXE-03 opção certa conta como acerto e passa para a próxima', () {
    final session = ExerciseSession(tenWords, random: Random(7));
    final first = session.current!;

    final result = session.answer(first.correctOption);

    expect(result.correct, isTrue);
    expect(result.chosen, 't6');
    expect(result.word.writing, 'w6');
    expect(session.current!.word.writing, 'w2');
    expect(session.correctCount, 1);
    expect(session.wrongCount, 0);
  });

  test('EXE-04 opção errada conta como erro, mostra a certa e passa para a próxima', () {
    final session = ExerciseSession(tenWords, random: Random(7));

    final result = session.answer('t5');

    expect(result.correct, isFalse);
    expect(result.chosen, 't5');
    expect(result.correctOption, 't6');
    expect(session.current!.word.writing, 'w2');
    expect(session.correctCount, 0);
    expect(session.wrongCount, 1);
  });

  test('EXE-05 fim do exercício com o placar', () {
    final session = ExerciseSession(tenWords, random: Random(7));
    var index = 0;
    while (!session.finished) {
      final q = session.current!;
      session.answer(index == 3 ? q.options.firstWhere((o) => o != q.correctOption) : q.correctOption);
      index++;
    }

    expect(session.correctCount, 9);
    expect(session.wrongCount, 1);
    expect(session.current, isNull);
    expect(session.answers, hasLength(10));
    expect(session.answers[3].word.writing, 'w8');
    expect(session.answers[3].correct, isFalse);
    expect(() => session.answer('t1'), throwsStateError);
  });

  test('EXE-06 lição pequena mostra todas as opções', () {
    final three = [word(1), word(2), word(3)];
    final session = ExerciseSession(three, random: Random(1));
    for (final q in session.questions) {
      expect(q.options, hasLength(3));
      expect(q.options.toSet(), {'t1', 't2', 't3'});
    }

    final one = ExerciseSession([word(9)], random: Random(1));
    expect(one.questions.single.options, ['t9']);
  });
}
