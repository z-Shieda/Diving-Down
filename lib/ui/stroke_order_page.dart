import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/writing/stroke_library.dart';
import '../domain/writing/stroke_practice.dart';
import '../l10n/app_localizations.dart';
import 'stroke_practice_view.dart';

/// Abre a ordem dos traços de [char].
void openStrokeOrder(BuildContext context, String char, List<Stroke> strokes) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => StrokeOrderPage(char: char, strokes: strokes),
    ),
  );
}

/// A ordem dos traços: animação traço a traço na ordem do KanjiVG, cada um com o número
/// (ORD-01), Repetir (ORD-02) e Anterior/Próximo com "3 de 4" (ORD-03).
class StrokeOrderPage extends StatefulWidget {
  const StrokeOrderPage({super.key, required this.char, required this.strokes});

  final String char;

  /// Os traços do KanjiVG, na caixa 0-109.
  final List<Stroke> strokes;

  /// Tempo de desenho de cada traço.
  static const perStroke = Duration(milliseconds: 700);

  @override
  State<StrokeOrderPage> createState() => _StrokeOrderPageState();
}

class _StrokeOrderPageState extends State<StrokeOrderPage> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: StrokeOrderPage.perStroke * widget.strokes.length)
    ..forward();

  /// Passo a passo; nulo enquanto a animação manda.
  StrokeStepper? _stepper;

  bool _practicing = false;

  int get _total => widget.strokes.length;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// ORD-02: recomeça do primeiro traço.
  void _replay() {
    setState(() => _stepper = null);
    _controller.forward(from: 0);
  }

  /// ORD-03: para a animação e anda um traço.
  void _step(void Function(StrokeStepper s) move) {
    _controller.stop();
    setState(() {
      final stepper = _stepper ??= StrokeStepper(_total, shown: math.max(1, (_controller.value * _total).floor()));
      move(stepper);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stepper = _stepper;
    return Scaffold(
      appBar: AppBar(title: Text('${l.writingStrokeOrder}: ${widget.char}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          // ORD-04: Praticar troca a animação pelo modelo apagado.
          child: _practicing
              ? StrokePracticeView(strokes: widget.strokes)
              : Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) => StrokeOrderBoard(
                              strokes: widget.strokes,
                              progress: stepper?.shown.toDouble() ?? _controller.value * _total,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (stepper != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l.writingStrokeStep(stepper.shown, stepper.total),
                          key: const ValueKey('stroke-step'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _step((s) => s.previous()),
                          icon: const Icon(Icons.chevron_left),
                          label: Text(l.writingPrevious),
                        ),
                        OutlinedButton.icon(
                          onPressed: _replay,
                          icon: const Icon(Icons.replay),
                          label: Text(l.writingReplay),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _step((s) => s.next()),
                          icon: const Icon(Icons.chevron_right),
                          label: Text(l.writingNext),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            _controller.stop();
                            setState(() => _practicing = true);
                          },
                          icon: const Icon(Icons.edit),
                          label: Text(l.writingPractice),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// O caractere com os traços até [progress] (2,5 = dois inteiros e metade do terceiro) e o
/// número de cada traço já começado, no início dele.
class StrokeOrderBoard extends StatelessWidget {
  const StrokeOrderBoard({super.key, required this.strokes, required this.progress});

  final List<Stroke> strokes;
  final double progress;

  static const box = 109.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / box;
          final started = math.min(strokes.length, progress.ceil());
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  key: const ValueKey('stroke-order-paint'),
                  painter: StrokeOrderPainter(
                    strokes: strokes,
                    progress: progress,
                    ink: scheme.onSurface,
                    guide: scheme.outlineVariant,
                    current: scheme.primary,
                  ),
                ),
              ),
              for (var i = 0; i < started; i++)
                Positioned(
                  left: strokes[i].points.first.x * scale - 18,
                  top: strokes[i].points.first.y * scale - 18,
                  child: Text(
                    '${i + 1}',
                    key: ValueKey('stroke-number-${i + 1}'),
                    style: TextStyle(color: scheme.primary, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Pinta o modelo apagado e, por cima, os traços até [progress].
class StrokeOrderPainter extends CustomPainter {
  StrokeOrderPainter({
    required this.strokes,
    required this.progress,
    required this.ink,
    required this.guide,
    required this.current,
  });

  final List<Stroke> strokes;
  final double progress;
  final Color ink;
  final Color guide;
  final Color current;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / StrokeOrderBoard.box);
    Paint pen(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in strokes) {
      canvas.drawPath(_path(s.points), pen(guide));
    }
    for (var i = 0; i < strokes.length && i < progress; i++) {
      final points = strokes[i].points;
      final part = math.min(1.0, progress - i);
      final n = math.max(1, (points.length * part).ceil());
      canvas.drawPath(_path(points.sublist(0, n)), pen(part < 1 ? current : ink));
    }
  }

  static Path _path(List<InkPoint> p) {
    final path = Path()..moveTo(p.first.x, p.first.y);
    for (final q in p.skip(1)) {
      path.lineTo(q.x, q.y);
    }
    if (p.length == 1) path.lineTo(p.first.x + 0.1, p.first.y);
    return path;
  }

  @override
  bool shouldRepaint(StrokeOrderPainter old) => old.progress != progress || old.strokes != strokes;
}
