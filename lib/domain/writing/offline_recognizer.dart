import 'dart:math' as math;
import 'dart:typed_data';

import 'stroke_library.dart';

/// Reconhecedor offline: os caracteres do conjunto mais parecidos com a tinta (REC-06 a REC-08).
///
/// Normaliza a tinta e cada modelo para a mesma caixa (mantendo a proporção), reamostra
/// cada traço em [points] pontos e compara as sequências de traços por programação
/// dinâmica: pular um traço custa [_skip], trocar dois traços vizinhos é tolerado com
/// [_swap]. O custo de um par de traços soma a distância dos pontos e a das direções.
/// A posição e o tamanho do caractere no quadro entram com peso pequeno, para separar
/// kana pequeno e grande (ぁ/あ), que têm a mesma forma.
class OfflineRecognizer {
  OfflineRecognizer(StrokeLibrary library) {
    for (final char in library.characters) {
      final strokes = library.strokesOf(char)!;
      _models.add(_Features.of(char, strokes, 109, 109));
    }
  }

  static const points = 12;
  static const _skip = 0.6;
  static const _swap = 0.05;
  static const _dirWeight = 0.15;
  static const _boxWeight = 0.3;
  static const _strokeWindow = 2;

  final List<_Features> _models = [];

  /// [count] pontos (x, y intercalados) igualmente espaçados ao longo do traço; um toque vira
  /// [count] pontos iguais. A prática por cima usa a mesma reamostragem.
  static Float64List resample(List<InkPoint> input, int count) => _Features._resample(input, count);

  /// Os [limit] caracteres mais parecidos, do mais para o menos parecido.
  /// Tinta vazia não tem candidatos.
  List<String> recognize(Ink ink, {int limit = 5}) {
    if (ink.strokes.isEmpty) return const [];
    final query = _Features.of('', ink.strokes, ink.width, ink.height);
    final n = query.strokeCount;

    // Modelos com nº de traços perto do escrito; alarga até haver [limit] (EDGE-03).
    var window = _strokeWindow;
    List<_Features> pool;
    while (true) {
      pool = [for (final m in _models) if ((m.strokeCount - n).abs() <= window) m];
      if (pool.length >= limit || pool.length == _models.length) break;
      window++;
    }

    final scored = [for (final m in pool) (m.char, _cost(query, m))];
    scored.sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final s in scored.take(limit)) s.$1];
  }

  static double _cost(_Features a, _Features b) {
    final n = a.strokeCount, m = b.strokeCount;
    final w = m + 1;
    final pair = Float64List(n * m);
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < m; j++) {
        pair[i * m + j] = _pair(a, i, b, j);
      }
    }
    final dp = Float64List((n + 1) * w);
    for (var i = 0; i <= n; i++) {
      for (var j = 0; j <= m; j++) {
        if (i == 0 && j == 0) continue;
        var best = double.infinity;
        if (i > 0) best = math.min(best, dp[(i - 1) * w + j] + _skip);
        if (j > 0) best = math.min(best, dp[i * w + j - 1] + _skip);
        if (i > 0 && j > 0) {
          best = math.min(best, dp[(i - 1) * w + j - 1] + pair[(i - 1) * m + j - 1]);
          if (i > 1 && j > 1) {
            best = math.min(
                best, dp[(i - 2) * w + j - 2] + pair[(i - 1) * m + j - 2] + pair[(i - 2) * m + j - 1] + _swap);
          }
        }
        dp[i * w + j] = best;
      }
    }
    final box = (a.cx - b.cx).abs() + (a.cy - b.cy).abs() + (a.w - b.w).abs() + (a.h - b.h).abs();
    return dp[n * w + m] + _boxWeight * box;
  }

  /// Distância média dos pontos mais a das direções entre o traço [i] de [a] e o [j] de [b].
  static double _pair(_Features a, int i, _Features b, int j) {
    final pa = a.pts, pb = b.pts;
    var oa = i * points * 2, ob = j * points * 2;
    var d = 0.0;
    for (var k = 0; k < points; k++, oa += 2, ob += 2) {
      final dx = pa[oa] - pb[ob], dy = pa[oa + 1] - pb[ob + 1];
      d += math.sqrt(dx * dx + dy * dy);
    }
    final da = a.dirs, db = b.dirs;
    oa = i * (points - 1) * 2;
    ob = j * (points - 1) * 2;
    var e = 0.0;
    for (var k = 0; k < points - 1; k++, oa += 2, ob += 2) {
      final dx = da[oa] - db[ob], dy = da[oa + 1] - db[ob + 1];
      e += math.sqrt(dx * dx + dy * dy);
    }
    return d / points + _dirWeight * e / (points - 1);
  }
}

/// Um caractere (ou a tinta) pronto para comparar.
class _Features {
  _Features(this.char, this.strokeCount, this.pts, this.dirs, this.cx, this.cy, this.w, this.h);

  final String char;
  final int strokeCount;

  /// Pontos reamostrados de cada traço, na caixa do caractere centrada em 0 e de lado 1.
  final Float64List pts;

  /// Direção (vetor unitário, ou zero) entre pontos vizinhos de cada traço.
  final Float64List dirs;

  /// Centro e tamanho do caractere em frações do quadro.
  final double cx, cy, w, h;

  static _Features of(String char, List<Stroke> strokes, double areaW, double areaH) {
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final s in strokes) {
      for (final p in s.points) {
        minX = math.min(minX, p.x);
        maxX = math.max(maxX, p.x);
        minY = math.min(minY, p.y);
        maxY = math.max(maxY, p.y);
      }
    }
    if (minX.isInfinite) minX = maxX = minY = maxY = 0;
    final side = math.max(maxX - minX, maxY - minY);
    final scale = side > 0 ? 1 / side : 1.0;
    final midX = (minX + maxX) / 2, midY = (minY + maxY) / 2;

    const p = OfflineRecognizer.points;
    final pts = Float64List(strokes.length * p * 2);
    final dirs = Float64List(strokes.length * (p - 1) * 2);
    for (var s = 0; s < strokes.length; s++) {
      final r = _resample(strokes[s].points, p);
      for (var k = 0; k < p; k++) {
        pts[(s * p + k) * 2] = (r[k * 2] - midX) * scale;
        pts[(s * p + k) * 2 + 1] = (r[k * 2 + 1] - midY) * scale;
      }
      for (var k = 0; k < p - 1; k++) {
        final dx = r[(k + 1) * 2] - r[k * 2], dy = r[(k + 1) * 2 + 1] - r[k * 2 + 1];
        final len = math.sqrt(dx * dx + dy * dy);
        if (len > 0) {
          dirs[(s * (p - 1) + k) * 2] = dx / len;
          dirs[(s * (p - 1) + k) * 2 + 1] = dy / len;
        }
      }
    }
    return _Features(char, strokes.length, pts, dirs, midX / areaW, midY / areaH, (maxX - minX) / areaW,
        (maxY - minY) / areaH);
  }

  /// [count] pontos igualmente espaçados ao longo do traço; um toque vira [count] pontos iguais.
  static Float64List _resample(List<InkPoint> input, int count) {
    final out = Float64List(count * 2);
    if (input.isEmpty) return out;
    final cum = Float64List(input.length);
    for (var i = 1; i < input.length; i++) {
      final dx = input[i].x - input[i - 1].x, dy = input[i].y - input[i - 1].y;
      cum[i] = cum[i - 1] + math.sqrt(dx * dx + dy * dy);
    }
    final total = cum[input.length - 1];
    var seg = 0;
    for (var k = 0; k < count; k++) {
      final target = total * k / (count - 1);
      while (seg < input.length - 2 && cum[seg + 1] < target) {
        seg++;
      }
      if (total == 0 || input.length == 1) {
        out[k * 2] = input[0].x;
        out[k * 2 + 1] = input[0].y;
        continue;
      }
      final a = input[seg], b = input[seg + 1];
      final span = cum[seg + 1] - cum[seg];
      final f = span > 0 ? ((target - cum[seg]) / span).clamp(0.0, 1.0) : 0.0;
      out[k * 2] = a.x + (b.x - a.x) * f;
      out[k * 2 + 1] = a.y + (b.y - a.y) * f;
    }
    return out;
  }
}
