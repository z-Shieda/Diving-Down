import 'dart:math';

import '../data/database.dart';

/// Estado de um cartão na agenda: intervalo em dias e fator de facilidade.
class CardState {
  const CardState({this.interval = 0, this.ease = 2.5});

  final int interval;
  final double ease;
}

/// SM-2 adaptado (AD-008): tabela de intervalos do design.md.
abstract final class Scheduler {
  /// Cada `max` garante SRS-05, SRS-06 e SRS-07 mesmo com arredondamento.
  static CardState next(CardState state, Grade grade) {
    final CardState(:interval, :ease) = state;
    final hard = max(1, (interval * 1.2).round());
    final good = max(hard + 1, (interval * ease).round());
    return switch (grade) {
      Grade.again => CardState(interval: 1, ease: max(1.3, ease - 0.20)),
      Grade.hard => CardState(interval: hard, ease: max(1.3, ease - 0.15)),
      Grade.good => CardState(interval: good, ease: ease),
      Grade.easy => CardState(
          interval: max(good + 1, (interval * ease * 1.3).round()),
          ease: ease + 0.15,
        ),
    };
  }
}
