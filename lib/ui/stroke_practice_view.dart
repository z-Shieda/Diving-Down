import 'package:flutter/material.dart';

import '../domain/writing/stroke_library.dart';
import '../domain/writing/stroke_practice.dart';
import '../l10n/app_localizations.dart';
import 'writing_canvas.dart';

/// Praticar por cima: o modelo apagado, cada traço certo pintado na ordem e um aviso para traço
/// fora da ordem, invertido ou que não casa (ORD-04 a ORD-09).
class StrokePracticeView extends StatefulWidget {
  const StrokePracticeView({super.key, required this.strokes});

  /// Os traços do KanjiVG, na caixa 0-109.
  final List<Stroke> strokes;

  @override
  State<StrokePracticeView> createState() => _StrokePracticeViewState();
}

class _StrokePracticeViewState extends State<StrokePracticeView> {
  late final _session = PracticeSession(widget.strokes);
  PracticeVerdict? _verdict;
  double _side = 300;

  void _judge(Stroke drawn) {
    if (_session.done) return;
    // O traço escrito vai para a caixa do modelo.
    final k = StrokePracticePainter.box / _side;
    final inBox = Stroke([for (final p in drawn.points) InkPoint(p.x * k, p.y * k, t: p.t)]);
    setState(() => _verdict = _session.judge(inBox));
  }

  void _restart() => setState(() {
        _session.restart();
        _verdict = null;
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final verdict = _verdict;
    final message = _session.done
        ? null
        : switch (verdict?.result) {
            PracticeResult.outOfOrder => l.writingOutOfOrder(verdict!.strokeNumber!),
            PracticeResult.reversed => l.writingReversed,
            PracticeResult.retry => l.writingTryAgain,
            _ => null,
          };
    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(builder: (context, constraints) {
                _side = constraints.maxWidth;
                return WritingCanvas(
                  // O traço escrito some depois do julgamento; o certo aparece pintado no modelo.
                  strokes: const [],
                  onStroke: _judge,
                  background: CustomPaint(
                    key: const ValueKey('practice-paint'),
                    painter: StrokePracticePainter(
                      strokes: widget.strokes,
                      painted: _session.painted,
                      model: scheme.onSurface.withValues(alpha: 0.15),
                      ink: scheme.primary,
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (message != null)
          Text(message, key: const ValueKey('practice-message'), style: TextStyle(color: scheme.error, fontSize: 16)),
        if (_session.done) ...[
          Text(l.writingDone, style: Theme.of(context).textTheme.headlineSmall),
          Text(l.writingPracticeErrors(_session.errors)),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.replay), label: Text(l.writingPracticeAgain)),
        ],
      ],
    );
  }
}

/// O modelo apagado e os [painted] primeiros traços pintados.
class StrokePracticePainter extends CustomPainter {
  StrokePracticePainter({required this.strokes, required this.painted, required this.model, required this.ink});

  final List<Stroke> strokes;
  final int painted;

  /// Cor do modelo apagado.
  final Color model;
  final Color ink;

  static const box = 109.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / box);
    Paint pen(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final (i, s) in strokes.indexed) {
      final path = Path()..moveTo(s.points.first.x, s.points.first.y);
      for (final q in s.points.skip(1)) {
        path.lineTo(q.x, q.y);
      }
      canvas.drawPath(path, pen(i < painted ? ink : model));
    }
  }

  @override
  bool shouldRepaint(StrokePracticePainter old) => old.painted != painted || old.model != model || old.ink != ink;
}
