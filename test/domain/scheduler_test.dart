import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

/// Intervalo depois de [grade], a partir de um cartão em ([interval], [ease]).
int after(int interval, double ease, Grade grade) =>
    Scheduler.next(CardState(interval: interval, ease: ease), grade).interval;

Review review(int id, DateTime at, Grade grade, {bool practice = false}) => Review(
      id: id,
      cardId: 1,
      grade: grade,
      isPractice: practice,
      reviewedAt: at,
      uuid: 'r${id.toString().padLeft(6, '0')}',
    );

void main() {
  test('SRS-10 intervalo não passa de 36500 dias', () {
    // Um "Bom" por dia, durante 60 dias: sem teto, a data estoura.
    final start = DateTime(2026, 1, 1, 12);
    final history = [
      for (var i = 0; i < 60; i++)
        review(i + 1, DateTime(start.year, start.month, start.day + i, 12), Grade.good),
    ];

    final schedule = Scheduler.fromHistory(history);

    expect(schedule.state.interval, 36500);
    final lastDay = DateTime(2026, 1, 60);
    expect(schedule.nextDate, DateTime(lastDay.year, lastDay.month, lastDay.day + 36500));
    expect(schedule.nextDate!.isAfter(lastDay), isTrue);
    for (final grade in [Grade.hard, Grade.good, Grade.easy]) {
      expect(after(36500, 2.5, grade), 36500, reason: '$grade');
    }
    expect(after(36500, 2.5, Grade.again), 1);
  });

  test('SRS-05 cartão novo dá 1, 1, 2 e 3 dias', () {
    const fresh = CardState();
    expect(fresh.interval, 0);
    expect(fresh.ease, 2.5);

    expect(Scheduler.next(fresh, Grade.again).interval, 1);
    expect(Scheduler.next(fresh, Grade.hard).interval, 1);
    expect(Scheduler.next(fresh, Grade.good).interval, 2);
    expect(Scheduler.next(fresh, Grade.easy).interval, 3);
  });

  test('SRS-05 fator de facilidade segue a tabela do design', () {
    double easeAfter(double ease, Grade grade) =>
        Scheduler.next(CardState(interval: 10, ease: ease), grade).ease;

    expect(easeAfter(2.5, Grade.again), closeTo(2.3, 1e-9));
    expect(easeAfter(2.5, Grade.hard), closeTo(2.35, 1e-9));
    expect(easeAfter(2.5, Grade.good), closeTo(2.5, 1e-9));
    expect(easeAfter(2.5, Grade.easy), closeTo(2.65, 1e-9));
    // O piso é 1.3.
    expect(easeAfter(1.4, Grade.again), closeTo(1.3, 1e-9));
    expect(easeAfter(1.35, Grade.hard), closeTo(1.3, 1e-9));
    expect(easeAfter(1.3, Grade.again), closeTo(1.3, 1e-9));
  });

  test('SRS-04 Errei volta no dia seguinte', () {
    expect(after(0, 2.5, Grade.again), 1);
    expect(after(1, 1.3, Grade.again), 1);
    expect(after(30, 2.5, Grade.again), 1);
    expect(after(365, 2.65, Grade.again), 1);
  });

  test('SRS-05 Fácil maior que Bom maior que Difícil', () {
    // (intervalo, ease) -> Difícil, Bom, Fácil, calculados à mão pela tabela.
    const cases = [
      (0, 2.5, 1, 2, 3), // cartão novo
      (1, 1.3, 1, 2, 3), // arredondamento empataria: 1.2, 1.3 e 1.69 viram 1, 1 e 2
      (1, 2.5, 1, 3, 4), // 2.5 vira 3; 3.25 viraria 3, empate com Bom
      (4, 1.3, 5, 6, 7), // 4.8 vira 5; 5.2 viraria 5, empate com Difícil
      (10, 2.5, 12, 25, 33),
      (100, 2.0, 120, 200, 260),
    ];
    for (final (interval, ease, hard, good, easy) in cases) {
      final reason = 'intervalo $interval, ease $ease';
      expect(after(interval, ease, Grade.hard), hard, reason: reason);
      expect(after(interval, ease, Grade.good), good, reason: reason);
      expect(after(interval, ease, Grade.easy), easy, reason: reason);
      expect(easy, greaterThan(good), reason: reason);
      expect(good, greaterThan(hard), reason: reason);
    }
  });

  test('SRS-06 Difícil dá pelo menos 1 dia', () {
    expect(after(0, 2.5, Grade.hard), 1);
    expect(after(0, 1.3, Grade.hard), 1);
    expect(after(1, 1.3, Grade.hard), 1);
  });

  test('SRS-07 Bom em sequência aumenta o intervalo', () {
    List<int> goodSequence(double ease, int times) {
      var state = CardState(ease: ease);
      return [
        for (var i = 0; i < times; i++)
          (state = Scheduler.next(state, Grade.good)).interval,
      ];
    }

    expect(goodSequence(2.5, 4), [2, 5, 13, 33]);
    expect(goodSequence(1.3, 6), [2, 3, 5, 7, 9, 12]);
    // Intervalo 1 com ease 1.3: 1.3 arredondado empataria em 1.
    expect(after(1, 1.3, Grade.good), 2);
  });

  test('SRS-01 sem resposta que conte é novo', () {
    final none = Scheduler.fromHistory(const []);
    expect(none.isNew, isTrue);
    expect(none.nextDate, isNull);
    expect(none.state.interval, 0);
    expect(none.state.ease, 2.5);

    final practiceOnly = Scheduler.fromHistory([
      review(1, DateTime(2026, 11, 10, 9), Grade.good, practice: true),
      review(2, DateTime(2026, 11, 11, 9), Grade.again, practice: true),
    ]);
    expect(practiceOnly.isNew, isTrue);
    expect(practiceOnly.nextDate, isNull);
    expect(practiceOnly.state.interval, 0);
  });

  test('SRS-02 primeira resposta do dia define a data', () {
    DateTime? next(DateTime at, Grade grade) =>
        Scheduler.fromHistory([review(1, at, grade)]).nextDate;

    // A hora da resposta não entra na conta: só o dia de calendário.
    expect(next(DateTime(2026, 11, 10, 8), Grade.again), DateTime(2026, 11, 11));
    expect(next(DateTime(2026, 11, 10, 23, 59, 59), Grade.hard), DateTime(2026, 11, 11));
    expect(next(DateTime(2026, 11, 10, 0, 0, 1), Grade.good), DateTime(2026, 11, 12));
    expect(next(DateTime(2026, 11, 10, 12), Grade.easy), DateTime(2026, 11, 13));
    // Vira mês e ano.
    expect(next(DateTime(2026, 11, 30, 12), Grade.good), DateTime(2026, 12, 2));
    expect(next(DateTime(2026, 12, 31, 12), Grade.easy), DateTime(2027, 1, 3));

    final answered = Scheduler.fromHistory([review(1, DateTime(2026, 11, 10, 12), Grade.good)]);
    expect(answered.isNew, isFalse);
    expect(answered.firstDay, DateTime(2026, 11, 10));

    // Atraso não muda o cálculo: Bom com intervalo 2 dá 5, contados do dia da resposta.
    final late = Scheduler.fromHistory([
      review(1, DateTime(2026, 11, 10, 12), Grade.good),
      review(2, DateTime(2026, 11, 20, 12), Grade.good),
    ]);
    expect(late.state.interval, 5);
    expect(late.nextDate, DateTime(2026, 11, 25));
    expect(late.firstDay, DateTime(2026, 11, 10));
  });

  test('SRS-03 segunda resposta do dia não muda a data', () {
    final goodThenAgain = Scheduler.fromHistory([
      review(1, DateTime(2026, 11, 10, 10), Grade.good),
      review(2, DateTime(2026, 11, 10, 18), Grade.again),
    ]);
    expect(goodThenAgain.nextDate, DateTime(2026, 11, 12));
    expect(goodThenAgain.state.interval, 2);
    expect(goodThenAgain.state.ease, closeTo(2.5, 1e-9));

    final againThenEasy = Scheduler.fromHistory([
      review(1, DateTime(2026, 11, 10, 10), Grade.again),
      review(2, DateTime(2026, 11, 10, 18), Grade.easy),
    ]);
    expect(againThenEasy.nextDate, DateTime(2026, 11, 11));

    // A ordem é por data e depois por id, não a da lista recebida.
    final sameSecond = DateTime(2026, 11, 10, 10);
    expect(
      Scheduler.fromHistory([
        review(9, DateTime(2026, 11, 10, 18), Grade.again),
        review(5, sameSecond, Grade.easy),
        review(4, sameSecond, Grade.good),
      ]).nextDate,
      DateTime(2026, 11, 12),
    );

    // Um segundo depois da meia-noite já é outro dia, e conta.
    // Errei dá intervalo 1 e ease 2.3; Bom dá max(2, round(2.3)) = 2.
    final acrossMidnight = Scheduler.fromHistory([
      review(1, DateTime(2026, 11, 10, 23, 59, 59), Grade.again),
      review(2, DateTime(2026, 11, 11, 0, 0, 0), Grade.good),
    ]);
    expect(acrossMidnight.state.interval, 2);
    expect(acrossMidnight.nextDate, DateTime(2026, 11, 13));
  });

  test('SRS-08 agenda sai do histórico', () {
    final history = [
      review(1, DateTime(2026, 11, 1, 9), Grade.good), // intervalo 2, ease 2.5
      review(2, DateTime(2026, 11, 3, 9), Grade.hard), // round(2.4) = 2, ease 2.35
      review(3, DateTime(2026, 11, 5, 9), Grade.easy), // max(6, round(6.11)) = 6, ease 2.5
      review(4, DateTime(2026, 11, 11, 9), Grade.again), // 1, ease 2.3
      review(5, DateTime(2026, 11, 12, 9), Grade.good), // max(2, round(2.3)) = 2
    ];

    final schedule = Scheduler.fromHistory(history);
    expect(schedule.state.interval, 2);
    expect(schedule.state.ease, closeTo(2.3, 1e-9));
    expect(schedule.nextDate, DateTime(2026, 11, 14));
    expect(schedule.firstDay, DateTime(2026, 11, 1));

    // O mesmo histórico, em qualquer ordem, dá a mesma agenda.
    final reversed = Scheduler.fromHistory(history.reversed.toList());
    expect(reversed.state.interval, 2);
    expect(reversed.state.ease, closeTo(2.3, 1e-9));
    expect(reversed.nextDate, DateTime(2026, 11, 14));
  });

  test('DAY-07 treino não muda a agenda', () {
    final withoutPractice = [review(1, DateTime(2026, 11, 10, 9), Grade.good)];
    final practiceLater = Scheduler.fromHistory([
      ...withoutPractice,
      review(2, DateTime(2026, 11, 11, 9), Grade.again, practice: true),
    ]);
    expect(practiceLater.state.interval, 2);
    expect(practiceLater.nextDate, DateTime(2026, 11, 12));

    // Treino antes, no mesmo dia, não gasta a resposta que conta.
    final practiceFirst = Scheduler.fromHistory([
      review(1, DateTime(2026, 11, 10, 8), Grade.again, practice: true),
      review(2, DateTime(2026, 11, 10, 9), Grade.easy),
    ]);
    expect(practiceFirst.state.interval, 3);
    expect(practiceFirst.nextDate, DateTime(2026, 11, 13));
  });

  test('MRG-02 agenda igual com o histórico juntado', () {
    // As mesmas revisões nos dois aparelhos: mesmo uuid e data, id local diferente e em
    // outra ordem. Duas no mesmo instante: o desempate decide qual conta no dia (SRS-03).
    final at = DateTime(2026, 11, 20, 8, 15, 5);
    Review same(int id, String uuid, Grade grade, DateTime when) =>
        Review(id: id, cardId: 1, grade: grade, isPractice: false, reviewedAt: when, uuid: uuid);
    final onA = [
      same(1, 'b7e0', Grade.easy, at),
      same(2, '3c1d', Grade.again, at),
      same(3, 'f00d', Grade.good, DateTime(2026, 11, 22, 9)),
    ];
    final onB = [
      same(40, 'f00d', Grade.good, DateTime(2026, 11, 22, 9)),
      same(41, '3c1d', Grade.again, at),
      same(42, 'b7e0', Grade.easy, at),
    ];

    final a = Scheduler.fromHistory(onA);
    final b = Scheduler.fromHistory(onB);

    expect((b.state.interval, b.state.ease, b.firstDay, b.nextDate),
        (a.state.interval, a.state.ease, a.firstDay, a.nextDate));
    // Conta a de menor uuid ('3c1d', Errei) no dia 20, depois Bom no dia 22.
    final expected = Scheduler.fromHistory([
      same(1, 'a', Grade.again, at),
      same(2, 'b', Grade.good, DateTime(2026, 11, 22, 9)),
    ]);
    expect((a.state.interval, a.state.ease, a.nextDate),
        (expected.state.interval, expected.state.ease, expected.nextDate));
  });
}
