import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/kana/kana_status.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;

/// Revisão do cartão do kana no dia [day] de novembro de 2026, às [hour] horas.
Review review(Grade grade, int day, {int hour = 9, bool practice = false}) => Review(
      id: ++_id,
      cardId: 1,
      grade: grade,
      isPractice: practice,
      reviewedAt: DateTime(2026, 11, day, hour),
      uuid: 'r$_id',
    );

/// Resposta do quiz no dia [day] de novembro de 2026, às [hour] horas.
KanaQuizAttempt attempt(bool correct, int day, {int hour = 9}) => KanaQuizAttempt(
      id: ++_id,
      kana: 'あ',
      correct: correct,
      answeredAt: DateTime(2026, 11, day, hour),
      uuid: 'q$_id',
    );

int interval(List<Review> reviews) => Scheduler.fromHistory(reviews).state.interval;

void main() {
  test('STATE-01 sem revisão contada é Novo', () {
    expect(KanaStatusRules.fromReviews(const []), KanaStatus.newKana);

    final onlyPractice = [review(Grade.good, 1, practice: true), review(Grade.easy, 2, practice: true)];
    expect(KanaStatusRules.fromReviews(onlyPractice), KanaStatus.newKana);
  });

  test('STATE-02 intervalo menor que 7 é Aprendendo', () {
    final one = [review(Grade.good, 1)];
    expect(interval(one), 2);
    expect(KanaStatusRules.fromReviews(one), KanaStatus.learning);

    final six = [review(Grade.good, 1), review(Grade.good, 3), review(Grade.hard, 8)];
    expect(interval(six), 6);
    expect(KanaStatusRules.fromReviews(six), KanaStatus.learning);

    final withPractice = [review(Grade.good, 1), review(Grade.easy, 2, practice: true)];
    expect(interval(withPractice), 2);
    expect(KanaStatusRules.fromReviews(withPractice), KanaStatus.learning);
  });

  test('STATE-03 intervalo de 7 ou mais é Aprendido', () {
    final seven = [review(Grade.good, 1), review(Grade.easy, 3)];
    expect(interval(seven), 7);
    expect(KanaStatusRules.fromReviews(seven), KanaStatus.learned);

    final thirteen = [review(Grade.good, 1), review(Grade.good, 3), review(Grade.good, 8)];
    expect(interval(thirteen), 13);
    expect(KanaStatusRules.fromReviews(thirteen), KanaStatus.learned);
  });

  test('STATE-02 Errei depois de Aprendido volta a Aprendendo', () {
    final reviews = [review(Grade.good, 1), review(Grade.easy, 3), review(Grade.again, 10)];
    expect(interval(reviews), 1);
    expect(KanaStatusRules.fromReviews(reviews), KanaStatus.learning);
  });

  test('STATE-04 quiz sem acerto é Novo', () {
    expect(KanaStatusRules.fromQuiz(const []), KanaStatus.newKana);
    expect(
      KanaStatusRules.fromQuiz([attempt(false, 1), attempt(false, 2), attempt(false, 3)]),
      KanaStatus.newKana,
    );
  });

  test('STATE-05 três dias de acerto depois do erro é Aprendido', () {
    final afterError = [
      attempt(true, 1),
      attempt(false, 2, hour: 8),
      attempt(true, 2, hour: 10),
      attempt(true, 2, hour: 20),
      attempt(true, 4),
      attempt(true, 5),
    ];
    expect(KanaStatusRules.fromQuiz(afterError), KanaStatus.learned);

    final noError = [attempt(true, 1, hour: 8), attempt(true, 1, hour: 22), attempt(true, 2), attempt(true, 3)];
    expect(KanaStatusRules.fromQuiz(noError), KanaStatus.learned);
  });

  test('STATE-05 três acertos no mesmo dia não é Aprendido', () {
    final sameDay = [attempt(true, 1, hour: 8), attempt(true, 1, hour: 12), attempt(true, 1, hour: 23)];
    expect(KanaStatusRules.fromQuiz(sameDay), KanaStatus.learning);

    final twoDays = [attempt(true, 1, hour: 8), attempt(true, 1, hour: 12), attempt(true, 2)];
    expect(KanaStatusRules.fromQuiz(twoDays), KanaStatus.learning);
  });

  test('STATE-06 acerto sem sequência é Aprendendo', () {
    expect(KanaStatusRules.fromQuiz([attempt(true, 1)]), KanaStatus.learning);
    expect(KanaStatusRules.fromQuiz([attempt(false, 1), attempt(true, 2)]), KanaStatus.learning);

    final hitsBeforeError = [attempt(true, 1), attempt(true, 2), attempt(false, 3)];
    expect(KanaStatusRules.fromQuiz(hitsBeforeError), KanaStatus.learning);
  });

  test('STATE-06 erro depois de Aprendido zera a sequência', () {
    final learned = [attempt(true, 1), attempt(true, 2), attempt(true, 3)];
    expect(KanaStatusRules.fromQuiz(learned), KanaStatus.learned);

    final thenError = [...learned, attempt(false, 4)];
    expect(KanaStatusRules.fromQuiz(thenError), KanaStatus.learning);

    final twoMoreDays = [...thenError, attempt(true, 5), attempt(true, 6)];
    expect(KanaStatusRules.fromQuiz(twoMoreDays), KanaStatus.learning);

    final thirdDay = [...twoMoreDays, attempt(true, 7)];
    expect(KanaStatusRules.fromQuiz(thirdDay), KanaStatus.learned);
  });

  test('STATE-07 somados é o mais avançado', () {
    const n = KanaStatus.newKana, l = KanaStatus.learning, d = KanaStatus.learned;
    final expected = {
      (n, n): n, (n, l): l, (n, d): d, //
      (l, n): l, (l, l): l, (l, d): d, //
      (d, n): d, (d, l): d, (d, d): d,
    };
    for (final MapEntry(key: (a, b), :value) in expected.entries) {
      expect(KanaStatusRules.combine(a, b), value, reason: '$a + $b');
    }
  });
}
