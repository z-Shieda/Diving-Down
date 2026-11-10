import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

/// Intervalo depois de [grade], a partir de um cartão em ([interval], [ease]).
int after(int interval, double ease, Grade grade) =>
    Scheduler.next(CardState(interval: interval, ease: ease), grade).interval;

void main() {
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
}
