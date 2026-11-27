import 'dart:math';

import '../data/database.dart';

/// Estado de um cartão na agenda: intervalo em dias e fator de facilidade.
class CardState {
  const CardState({this.interval = 0, this.ease = 2.5});

  final int interval;
  final double ease;
}

/// Agenda de um cartão, calculada do histórico. Sem [nextDate], o cartão é novo.
class CardSchedule {
  const CardSchedule({required this.state, this.firstDay, this.nextDate});

  final CardState state;

  /// Dia local da primeira resposta que contou.
  final DateTime? firstDay;

  /// Dia local em que o cartão vence.
  final DateTime? nextDate;

  bool get isNew => nextDate == null;
}

/// SM-2 adaptado (AD-008): tabela de intervalos do design.md.
abstract final class Scheduler {
  /// SRS-10: teto do intervalo, para a data não estourar.
  static const maxIntervalDays = 36500;

  /// Cada `max` garante SRS-05, SRS-06 e SRS-07 mesmo com arredondamento.
  static CardState next(CardState state, Grade grade) {
    final CardState(:interval, :ease) = state;
    final hard = max(1, (interval * 1.2).round());
    final good = max(hard + 1, (interval * ease).round());
    return switch (grade) {
      Grade.again => CardState(interval: 1, ease: max(1.3, ease - 0.20)),
      Grade.hard => CardState(interval: min(maxIntervalDays, hard), ease: max(1.3, ease - 0.15)),
      Grade.good => CardState(interval: min(maxIntervalDays, good), ease: ease),
      Grade.easy => CardState(
          interval: min(maxIntervalDays, max(good + 1, (interval * ease * 1.3).round())),
          ease: ease + 0.15,
        ),
    };
  }

  /// Agenda de um cartão a partir das revisões dele (SRS-08). Ignora as de
  /// treino (DAY-07) e as de um dia que já teve resposta contada (SRS-03). Revisões da
  /// mesma data desempatam pelo `uuid`, igual em todos os aparelhos (MRG-02); o `id` é local.
  static CardSchedule fromHistory(Iterable<Review> reviews) {
    final counted = reviews.where((r) => !r.isPractice).toList()
      ..sort((a, b) {
        final byDate = a.reviewedAt.compareTo(b.reviewedAt);
        return byDate != 0 ? byDate : a.uuid.compareTo(b.uuid);
      });

    var state = const CardState();
    final days = <DateTime>{};
    DateTime? firstDay;
    DateTime? lastDay;
    for (final review in counted) {
      final at = review.reviewedAt.toLocal();
      final day = DateTime(at.year, at.month, at.day);
      if (!days.add(day)) continue;
      state = next(state, review.grade);
      firstDay ??= day;
      lastDay = day;
    }

    return CardSchedule(
      state: state,
      firstDay: firstDay,
      nextDate: lastDay == null
          ? null
          : DateTime(lastDay.year, lastDay.month, lastDay.day + state.interval),
    );
  }
}
