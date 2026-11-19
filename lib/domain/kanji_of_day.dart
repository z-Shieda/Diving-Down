import 'dart:math';

import 'catalog/catalog.dart';

/// Escolhe o kanji do dia só pela data local (LOBBY-37, LOBBY-38).
class KanjiOfDay {
  KanjiOfDay._();

  static const _seed = 20261118;
  static final _epoch = DateTime.utc(2026, 1, 1);

  /// Uma permutação fixa da lista, indexada pelos dias desde 2026-01-01.
  /// O dia conta pela data local em UTC, para o horário de verão não pular dia.
  static KanjiEntry pick(List<KanjiEntry> kanji, DateTime now) {
    final perm = List<int>.generate(kanji.length, (i) => i)..shuffle(Random(_seed));
    final days = DateTime.utc(now.year, now.month, now.day).difference(_epoch).inDays;
    return kanji[perm[days % kanji.length]];
  }
}
