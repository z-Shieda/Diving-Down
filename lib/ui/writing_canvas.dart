import 'package:flutter/material.dart';

import '../domain/writing/stroke_library.dart';

/// O quadro de escrita: caneta, dedo ou mouse (AD-006), linha de grossura fixa, sem pressão.
///
/// Desenha os [strokes] já terminados e o traço em curso; ao levantar a caneta entrega o traço
/// em [onStroke], em pixels lógicos do quadro e com o tempo de cada ponto em ms (REC-02). Um
/// toque sem movimento vira um traço de um ponto (EDGE-02).
class WritingCanvas extends StatefulWidget {
  const WritingCanvas({
    super.key,
    required this.strokes,
    required this.onStroke,
    this.color,
    this.background,
  });

  final List<Stroke> strokes;
  final ValueChanged<Stroke> onStroke;

  /// Cor da tinta; padrão a cor do texto.
  final Color? color;

  /// Desenhado por baixo da tinta (o modelo apagado da prática).
  final Widget? background;

  /// Grossura fixa da linha, em pixels lógicos.
  static const strokeWidth = 6.0;

  @override
  State<WritingCanvas> createState() => _WritingCanvasState();
}

class _WritingCanvasState extends State<WritingCanvas> {
  List<InkPoint>? _current;
  int? _pointer;

  InkPoint _point(PointerEvent e) => InkPoint(e.localPosition.dx, e.localPosition.dy, t: e.timeStamp.inMilliseconds);

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    setState(() => _current = [_point(e)]);
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    setState(() => _current!.add(_point(e)));
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    final points = _current!;
    _pointer = null;
    setState(() => _current = null);
    widget.onStroke(Stroke(List.unmodifiable(points)));
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    setState(() => _current = null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _cancel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          border: Border.all(color: scheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (widget.background != null) widget.background!,
              CustomPaint(
                key: const ValueKey('writing-ink'),
                painter: InkPainter(
                  strokes: [...widget.strokes, if (_current != null) Stroke(List.of(_current!))],
                  color: widget.color ?? scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pinta a tinta: cada traço como linha, um traço de um ponto como bolinha.
class InkPainter extends CustomPainter {
  InkPainter({required this.strokes, required this.color});

  final List<Stroke> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = WritingCanvas.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;
    for (final stroke in strokes) {
      final p = stroke.points;
      if (p.isEmpty) continue;
      if (p.length == 1) {
        canvas.drawCircle(Offset(p.first.x, p.first.y), WritingCanvas.strokeWidth / 2, dot);
        continue;
      }
      final path = Path()..moveTo(p.first.x, p.first.y);
      for (final q in p.skip(1)) {
        path.lineTo(q.x, q.y);
      }
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(InkPainter old) => true;
}
