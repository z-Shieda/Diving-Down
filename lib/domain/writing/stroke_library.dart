import 'dart:typed_data';

/// Um ponto da tinta: posição e instante em milissegundos (sem pressão da caneta, spec).
class InkPoint {
  const InkPoint(this.x, this.y, {this.t = 0});

  final double x;
  final double y;
  final int t;

  @override
  bool operator ==(Object other) => other is InkPoint && other.x == x && other.y == y && other.t == t;

  @override
  int get hashCode => Object.hash(x, y, t);

  @override
  String toString() => 'InkPoint($x, $y, t: $t)';
}

/// Um traço: os pontos na ordem em que foram desenhados.
class Stroke {
  const Stroke(this.points);

  final List<InkPoint> points;
}

/// A tinta do quadro: os traços na ordem em que foram desenhados, e o tamanho do quadro
/// (área de escrita) nas mesmas unidades dos pontos. O padrão é a caixa 0-108 do KanjiVG.
class Ink {
  const Ink(this.strokes, {this.width = 109, this.height = 109});

  final List<Stroke> strokes;
  final double width;
  final double height;
}

/// Os traços de cada caractere do conjunto, lidos de `assets/writing/strokes_v1.bin`.
///
/// Formato (little-endian, `tool/writing_data/README.md`): `DDWS`, versão u8, nº de
/// caracteres u32; por caractere, ponto de código u32 e nº de traços u8; por traço, nº
/// de pontos u16 e os pontos (x u8, y u8) na caixa 0-108 do KanjiVG.
class StrokeLibrary {
  StrokeLibrary._(this._strokes);

  final Map<String, List<Stroke>> _strokes;

  static StrokeLibrary parse(ByteData data) {
    if (data.lengthInBytes < 9 ||
        String.fromCharCodes([for (var i = 0; i < 4; i++) data.getUint8(i)]) != 'DDWS' ||
        data.getUint8(4) != 1) {
      throw const FormatException('strokes_v1.bin: cabeçalho inválido');
    }
    final count = data.getUint32(5, Endian.little);
    var o = 9;
    final strokes = <String, List<Stroke>>{};
    for (var i = 0; i < count; i++) {
      final char = String.fromCharCode(data.getUint32(o, Endian.little));
      final strokeCount = data.getUint8(o + 4);
      o += 5;
      final list = <Stroke>[];
      for (var s = 0; s < strokeCount; s++) {
        final points = data.getUint16(o, Endian.little);
        o += 2;
        list.add(Stroke([
          for (var p = 0; p < points; p++)
            InkPoint(data.getUint8(o + 2 * p).toDouble(), data.getUint8(o + 2 * p + 1).toDouble()),
        ]));
        o += 2 * points;
      }
      strokes[char] = List.unmodifiable(list);
    }
    if (o != data.lengthInBytes) throw const FormatException('strokes_v1.bin: tamanho inválido');
    return StrokeLibrary._(strokes);
  }

  /// Os traços de [char] na ordem e no sentido do KanjiVG; nulo fora do conjunto.
  List<Stroke>? strokesOf(String char) => _strokes[char];

  /// Os caracteres do conjunto, em ordem de ponto de código.
  Iterable<String> get characters => _strokes.keys;
}
