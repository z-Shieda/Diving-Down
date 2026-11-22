import 'dart:typed_data';

import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Um arquivo no formato do README do gerador, montado à mão.
ByteData file(List<(int, List<List<(int, int)>>)> chars) {
  final b = BytesBuilder()..add('DDWS'.codeUnits)..addByte(1);
  void u16(int v) => b.add([v & 0xFF, v >> 8]);
  void u32(int v) => b.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, v >> 24]);
  u32(chars.length);
  for (final (code, strokes) in chars) {
    u32(code);
    b.addByte(strokes.length);
    for (final s in strokes) {
      u16(s.length);
      for (final (x, y) in s) {
        b.add([x, y]);
      }
    }
  }
  return ByteData.sublistView(b.toBytes());
}

List<(double, double)> xy(Stroke s) => [for (final p in s.points) (p.x, p.y)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ORD-10 biblioteca lê caractere, nº de traços e ordem dos pontos', () {
    final lib = StrokeLibrary.parse(file([
      (0x4E00, [
        [(10, 50), (60, 50), (100, 52)],
      ]),
      (0x5341, [
        [(10, 50), (98, 50)],
        [(54, 8), (54, 100)],
      ]),
      (0x20B9F, [
        [(1, 2)],
      ]),
    ]));

    expect(lib.characters, ['一', '十', '𠮟']);
    expect(lib.strokesOf('一'), hasLength(1));
    expect(xy(lib.strokesOf('一')!.single), [(10.0, 50.0), (60.0, 50.0), (100.0, 52.0)]);
    expect(lib.strokesOf('十'), hasLength(2));
    expect(xy(lib.strokesOf('十')![0]), [(10.0, 50.0), (98.0, 50.0)]);
    expect(xy(lib.strokesOf('十')![1]), [(54.0, 8.0), (54.0, 100.0)]);
    expect(xy(lib.strokesOf('𠮟')!.single), [(1.0, 2.0)]);
    expect(lib.strokesOf('日'), isNull);
  });

  test('ORD-10 biblioteca recusa arquivo inválido', () {
    expect(() => StrokeLibrary.parse(ByteData.sublistView(Uint8List.fromList('XXXX'.codeUnits + [1, 0, 0, 0, 0]))),
        throwsFormatException);
    final cut = file([
      (0x4E00, [
        [(10, 50), (60, 50)],
      ]),
    ]);
    expect(() => StrokeLibrary.parse(ByteData.sublistView(cut, 0, cut.lengthInBytes - 1)), throwsA(anything));
  });

  test('REC-06 biblioteca do asset tem o conjunto com os traços do KanjiVG', () async {
    final lib = StrokeLibrary.parse(await rootBundle.load('assets/writing/strokes_v1.bin'));

    expect(lib.characters, hasLength(2910 + 176));
    expect(lib.characters, containsAll(['日', '語', '𠮟', 'あ', 'ヺ']));
    // 一: um traço da esquerda para a direita; 日: 4 traços, o 1º desce pela esquerda.
    final one = lib.strokesOf('一')!.single.points;
    expect(one.first.x, lessThan(one.last.x - 50));
    final sun = lib.strokesOf('日')!;
    expect(sun, hasLength(4));
    expect(sun[0].points.first.y, lessThan(sun[0].points.last.y - 40));
    expect(sun[0].points.first.x, lessThan(sun[1].points.first.x));
  });
}
