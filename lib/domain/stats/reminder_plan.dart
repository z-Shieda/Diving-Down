/// Horários do lembrete diário (LEMB-07, LEMB-08).
abstract final class ReminderPlan {
  /// Um horário local por dia de hoje a hoje+[days]-1, às [hour]:[minute]. Hoje sai quando já foi
  /// estudado ou quando o horário de hoje já chegou.
  static List<DateTime> fireTimes({
    required DateTime now,
    required int hour,
    required int minute,
    required bool studiedToday,
    int days = 30,
  }) {
    final times = [for (var i = 0; i < days; i++) DateTime(now.year, now.month, now.day + i, hour, minute)];
    if (studiedToday || !times.first.isAfter(now)) times.removeAt(0);
    return times;
  }
}
