import 'package:diving_down/domain/stats/reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final morning = DateTime(2026, 11, 23, 9, 30);

  test('T07 sem estudo e antes do horário hoje é o primeiro de 30', () {
    final times = ReminderPlan.fireTimes(now: morning, hour: 20, minute: 0, studiedToday: false);
    expect(times, hasLength(30));
    expect(times.first, DateTime(2026, 11, 23, 20));
    expect(times.last, DateTime(2026, 12, 22, 20));
  });

  test('LEMB-08 estudado hoje começa amanhã', () {
    final times = ReminderPlan.fireTimes(now: morning, hour: 20, minute: 0, studiedToday: true);
    expect(times.first, DateTime(2026, 11, 24, 20));
    expect(times, isNot(contains(DateTime(2026, 11, 23, 20))));
    // Os dias seguintes seguem agendados até hoje+29.
    expect(times, hasLength(29));
    expect(times.last, DateTime(2026, 12, 22, 20));
  });

  test('T07 horário de hoje já passou começa amanhã', () {
    final late = DateTime(2026, 11, 23, 20, 1);
    final times = ReminderPlan.fireTimes(now: late, hour: 20, minute: 0, studiedToday: false);
    expect(times.first, DateTime(2026, 11, 24, 20));
    expect(times, hasLength(29));

    // No minuto exato o aviso de hoje já não é agendado de novo.
    final exact = ReminderPlan.fireTimes(now: DateTime(2026, 11, 23, 20), hour: 20, minute: 0, studiedToday: false);
    expect(exact.first, DateTime(2026, 11, 24, 20));

    // Um minuto antes ainda entra.
    final before = ReminderPlan.fireTimes(now: DateTime(2026, 11, 23, 19, 59), hour: 20, minute: 0, studiedToday: false);
    expect(before.first, DateTime(2026, 11, 23, 20));
  });

  test('T07 um horário por dia seguido no horário pedido', () {
    final times = ReminderPlan.fireTimes(now: DateTime(2026, 12, 20, 6), hour: 7, minute: 45, studiedToday: false);
    expect(times, hasLength(30));
    for (var i = 0; i < times.length; i++) {
      // Dias seguidos, atravessando a virada do ano, sempre às 07:45.
      expect(times[i], DateTime(2026, 12, 20 + i, 7, 45));
    }
    expect(times.last, DateTime(2027, 1, 18, 7, 45));
  });
}
