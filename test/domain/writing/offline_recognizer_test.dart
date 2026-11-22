import 'dart:math' as math;

import 'package:diving_down/domain/writing/offline_recognizer.dart';
import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

late StrokeLibrary library;
late OfflineRecognizer recognizer;

/// Os traços do modelo, como se o usuário tivesse desenhado exatamente o KanjiVG.
Ink modelInk(String char) => Ink(library.strokesOf(char)!);

/// O modelo com tremor em cada ponto e deslocamento do caractere e de cada traço.
Ink shakyInk(String char, math.Random rnd) {
  double gauss() => math.sqrt(-2 * math.log(1 - rnd.nextDouble())) * math.cos(2 * math.pi * rnd.nextDouble());
  final dx = (rnd.nextDouble() * 2 - 1) * 8, dy = (rnd.nextDouble() * 2 - 1) * 8;
  return Ink([
    for (final s in library.strokesOf(char)!)
      () {
        final sx = (rnd.nextDouble() * 2 - 1) * 2, sy = (rnd.nextDouble() * 2 - 1) * 2;
        return Stroke([
          for (final p in s.points) InkPoint(p.x + dx + sx + gauss() * 1.5, p.y + dy + sy + gauss() * 1.5),
        ]);
      }(),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    library = StrokeLibrary.parse(await rootBundle.load('assets/writing/strokes_v1.bin'));
    recognizer = OfflineRecognizer(library);
  });

  test('REC-06 offline só devolve caracteres do conjunto', () {
    final set = library.characters.toSet();
    expect(set, hasLength(2910 + 176));
    final rnd = math.Random(6);
    for (var n = 1; n <= 12; n++) {
      final ink = Ink([
        for (var s = 0; s < n; s++)
          Stroke([for (var p = 0; p < 1 + rnd.nextInt(20); p++) InkPoint(rnd.nextDouble() * 300, rnd.nextDouble() * 300)]),
      ], width: 300, height: 300);
      final out = recognizer.recognize(ink);
      expect(out, hasLength(5));
      expect(out.every(set.contains), isTrue, reason: '$out');
      expect(out.toSet(), hasLength(5));
    }
    expect(recognizer.recognize(const Ink([])), isEmpty);
  });

  test('REC-07 modelo limpo em 1º para 99% do conjunto', () {
    final chars = library.characters.toList();
    final misses = [for (final c in chars) if (recognizer.recognize(modelInk(c)).first != c) c];
    // ignore: avoid_print
    print('REC-07 ${chars.length - misses.length}/${chars.length} em 1º; fora: ${misses.join()}');
    expect(chars.length - misses.length, greaterThanOrEqualTo((chars.length * 0.99).ceil()));
  });

  test('REC-08 modelo com tremor entre os 5 para 95% do conjunto', () {
    final rnd = math.Random(2026);
    final chars = library.characters.toList();
    final misses = [for (final c in chars) if (!recognizer.recognize(shakyInk(c, rnd)).contains(c)) c];
    // ignore: avoid_print
    print('REC-08 ${chars.length - misses.length}/${chars.length} entre os 5; fora: ${misses.join()}');
    expect(chars.length - misses.length, greaterThanOrEqualTo((chars.length * 0.95).ceil()));
  });

  test('EDGE-02 toque conta como traço', () {
    // ン: o ponto vira um toque, sem movimento.
    final model = library.strokesOf('ン')!;
    final tap = Ink([Stroke([model[0].points.first]), model[1]]);
    expect(recognizer.recognize(tap), contains('ン'));

    // Só toques ainda têm 5 candidatos, com o nº de traços igual ao de toques.
    final taps = Ink([
      for (final (x, y) in [(30.0, 30.0), (60.0, 40.0), (50.0, 80.0)]) Stroke([InkPoint(x, y)]),
    ]);
    final out = recognizer.recognize(taps);
    expect(out, hasLength(5));
    expect(out.every((c) => (library.strokesOf(c)!.length - 3).abs() <= 2), isTrue, reason: '$out');
  });

  test('EDGE-03 traços demais ainda mostram 5', () {
    final most = library.characters.map((c) => library.strokesOf(c)!.length).reduce(math.max);
    final ink = Ink([
      for (var s = 0; s < most + 11; s++)
        Stroke([InkPoint(5.0 + s * 2, 10), InkPoint(5.0 + s * 2, 90)]),
    ]);
    final out = recognizer.recognize(ink);
    expect(out, hasLength(5));
    expect(out.every(library.characters.toSet().contains), isTrue);
  });
}
