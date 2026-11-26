import 'dart:math' as math;
import 'dart:typed_data';

import 'offline_recognizer.dart';
import 'stroke_library.dart';

/// Passo a passo da ordem dos traços: quantos traços estão à mostra, de [total] (ORD-03).
/// A tela mostra "[shown] de [total]".
class StrokeStepper {
  /// [shown] é onde a animação estava quando a usuária tocou Próximo ou Anterior.
  StrokeStepper(this.total, {int? shown}) : shown = (shown ?? total).clamp(1, total);

  final int total;
  int shown;

  /// Mostra até o traço seguinte; no último, fica nele.
  void next() => shown = math.min(shown + 1, total);

  /// Mostra até o traço anterior; no primeiro, fica nele.
  void previous() => shown = math.max(shown - 1, 1);
}

enum PracticeResult { correct, outOfOrder, reversed, retry }

/// O julgamento de um traço escrito por cima do modelo (ORD-05 a ORD-08).
class PracticeVerdict {
  const PracticeVerdict(this.result, {this.strokeNumber});

  final PracticeResult result;

  /// Em [PracticeResult.outOfOrder], o número (a partir de 1) do traço do modelo que a usuária escreveu.
  final int? strokeNumber;
}

/// A prática por cima de um caractere: espera os traços do [model] na ordem e no sentido do KanjiVG.
///
/// O traço escrito chega nas mesmas coordenadas do modelo (caixa 0-108 do KanjiVG). Ele casa com um
/// traço do modelo quando, na caixa 0-1, o início e o fim ficam a até [endLimit] dos do modelo e a
/// forma reamostrada fica, em média, a até [shapeLimit].
class PracticeSession {
  PracticeSession(this.model);

  final List<Stroke> model;

  static const _box = 109.0;
  static const endLimit = 0.2;
  static const shapeLimit = 0.12;

  int _painted = 0;
  int _errors = 0;

  /// Traços já pintados; o próximo esperado é o de índice [painted] (ORD-05).
  int get painted => _painted;

  /// Traços errados até aqui: fora da ordem, invertidos e sem casar (ORD-09).
  int get errors => _errors;

  /// O último traço foi escrito: a tela mostra "Pronto!" (ORD-09).
  bool get done => _painted == model.length;

  /// "Praticar de novo": recomeça do primeiro traço, sem erros.
  void restart() {
    _painted = 0;
    _errors = 0;
  }

  PracticeVerdict judge(Stroke drawn) {
    if (done) throw StateError('a prática já terminou');
    final ink = _points(drawn.points);
    // O traço do modelo mais perto do escrito, em qualquer sentido (ORD-06): o esperado só vence
    // quando nenhum outro traço do modelo fica mais perto.
    int? best;
    var bestCost = double.infinity;
    for (var i = 0; i < model.length; i++) {
      final m = _points(model[i].points);
      final r = _reverse(m);
      if (!_matches(ink, m) && !_matches(ink, r)) continue;
      final cost = math.min(_shape(ink, m), _shape(ink, r));
      if (cost < bestCost) {
        bestCost = cost;
        best = i;
      }
    }
    if (best == _painted) {
      final expected = _points(model[_painted].points);
      if (!_reversed(ink, expected)) {
        _painted++;
        return const PracticeVerdict(PracticeResult.correct);
      }
      _errors++;
      return const PracticeVerdict(PracticeResult.reversed);
    }
    _errors++;
    if (best != null) return PracticeVerdict(PracticeResult.outOfOrder, strokeNumber: best + 1);
    return const PracticeVerdict(PracticeResult.retry);
  }

  /// O sentido do traço (ORD-07): sem a posição (cada forma centrada no próprio centro), o escrito
  /// fica mais perto do modelo invertido que do modelo. Comparar as duas distâncias, e não uma com
  /// um limite fixo, faz o limite acompanhar o tamanho do traço: um ponto curto invertido também
  /// fica mais longe do modelo que do modelo invertido.
  static bool _reversed(Float64List ink, Float64List model) {
    final i = _centered(ink);
    final m = _centered(model);
    return _shape(i, _reverse(m)) < _shape(i, m);
  }

  static Float64List _centered(Float64List p) {
    final n = p.length ~/ 2;
    var cx = 0.0, cy = 0.0;
    for (var k = 0; k < n; k++) {
      cx += p[k * 2];
      cy += p[k * 2 + 1];
    }
    cx /= n;
    cy /= n;
    final out = Float64List(p.length);
    for (var k = 0; k < n; k++) {
      out[k * 2] = p[k * 2] - cx;
      out[k * 2 + 1] = p[k * 2 + 1] - cy;
    }
    return out;
  }

  static Float64List _points(List<InkPoint> points) {
    final r = OfflineRecognizer.resample(points, OfflineRecognizer.points);
    for (var i = 0; i < r.length; i++) {
      r[i] /= _box;
    }
    return r;
  }

  static Float64List _reverse(Float64List p) {
    final n = p.length ~/ 2;
    final out = Float64List(p.length);
    for (var k = 0; k < n; k++) {
      out[k * 2] = p[(n - 1 - k) * 2];
      out[k * 2 + 1] = p[(n - 1 - k) * 2 + 1];
    }
    return out;
  }

  static double _dist(Float64List a, Float64List b, int k) =>
      math.sqrt(math.pow(a[k * 2] - b[k * 2], 2) + math.pow(a[k * 2 + 1] - b[k * 2 + 1], 2));

  static double _shape(Float64List a, Float64List b) {
    final n = a.length ~/ 2;
    var sum = 0.0;
    for (var k = 0; k < n; k++) {
      sum += _dist(a, b, k);
    }
    return sum / n;
  }

  static bool _matches(Float64List ink, Float64List model) {
    final last = ink.length ~/ 2 - 1;
    return _dist(ink, model, 0) <= endLimit && _dist(ink, model, last) <= endLimit && _shape(ink, model) <= shapeLimit;
  }
}
