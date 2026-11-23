import 'package:diving_down/domain/stats/streak.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 11, 23);
  DateTime day(int offset) => DateTime(today.year, today.month, today.day + offset);
  Set<DateTime> run(int from, int to) => {for (var i = from; i <= to; i++) day(i)};

  test('SEQ-04 sequência atual termina hoje ou ontem', () {
    // Termina hoje: hoje-2, hoje-1, hoje.
    final endsToday = Streak.from(run(-2, 0), today);
    expect(endsToday.current, 3);
    expect(endsToday.studiedToday, isTrue);

    // Hoje ainda sem estudo: termina ontem.
    final endsYesterday = Streak.from(run(-3, -1), today);
    expect(endsYesterday.current, 3);
    expect(endsYesterday.studiedToday, isFalse);

    // Sem hoje nem ontem: 0.
    final broken = Streak.from(run(-5, -2), today);
    expect(broken.current, 0);
    expect(broken.studiedToday, isFalse);

    // Um dia sem estudo no meio corta a sequência atual.
    expect(Streak.from({...run(-6, -4), ...run(-2, 0)}, today).current, 3);
  });

  test('SEQ-05 recorde é a maior sequência', () {
    // Recorde antigo de 5 dias, atual de 2.
    final streak = Streak.from({...run(-20, -16), ...run(-1, 0)}, today);
    expect(streak.current, 2);
    expect(streak.best, 5);

    // A atual é o recorde quando é a maior.
    expect(Streak.from({...run(-10, -9), ...run(-3, 0)}, today).best, 4);

    // Recorde conta mesmo quando a atual é 0.
    final old = Streak.from(run(-9, -3), today);
    expect(old.current, 0);
    expect(old.best, 7);

    // Um dia de buraco separa duas sequências: 3 e 3, não 6.
    expect(Streak.from({...run(-10, -8), ...run(-6, -4)}, today).best, 3);
  });

  test('T03 sequência atravessa a virada de mês e de ano', () {
    final newYear = DateTime(2027, 1, 1);
    final days = {DateTime(2026, 12, 30), DateTime(2026, 12, 31), newYear};
    final streak = Streak.from(days, newYear);
    expect(streak.current, 3);
    expect(streak.best, 3);

    final march = DateTime(2027, 3, 1);
    expect(Streak.from({DateTime(2027, 2, 27), DateTime(2027, 2, 28), march}, march).current, 3);
  });

  test('T03 sem nenhum dia estudado a sequência e o recorde são 0', () {
    final empty = Streak.from({}, today);
    expect(empty.current, 0);
    expect(empty.best, 0);
    expect(empty.studiedToday, isFalse);
  });
}
