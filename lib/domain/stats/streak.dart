/// Sequência atual e recorde de dias estudados seguidos (SEQ-04, SEQ-05).
class Streak {
  const Streak({required this.current, required this.best, required this.studiedToday});

  /// Dias seguidos que terminam hoje, ou ontem quando hoje ainda não foi estudado; senão 0.
  final int current;

  /// A maior sequência de dias seguidos em [days].
  final int best;

  final bool studiedToday;

  /// [days] e [today] são dias locais (meia-noite).
  static Streak from(Set<DateTime> days, DateTime today) {
    DateTime shift(DateTime d, int by) => DateTime(d.year, d.month, d.day + by);
    final set = {for (final d in days) DateTime(d.year, d.month, d.day)};
    final day = DateTime(today.year, today.month, today.day);

    var best = 0;
    for (final d in set) {
      if (set.contains(shift(d, -1))) continue; // só começa a contar no primeiro dia de cada sequência
      var length = 1;
      while (set.contains(shift(d, length))) {
        length++;
      }
      if (length > best) best = length;
    }

    final studiedToday = set.contains(day);
    var current = 0;
    var cursor = studiedToday ? day : shift(day, -1);
    while (set.contains(cursor)) {
      current++;
      cursor = shift(cursor, -1);
    }

    return Streak(current: current, best: best, studiedToday: studiedToday);
  }
}
