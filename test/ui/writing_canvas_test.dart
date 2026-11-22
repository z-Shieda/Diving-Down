import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:diving_down/ui/writing_canvas.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_shell_test.dart' show on;

/// O quadro sozinho, guardando os traços que entrega, como a tela faria.
Future<List<Stroke>> pumpCanvas(WidgetTester tester) async {
  final strokes = <Stroke>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox.square(
          dimension: 300,
          child: StatefulBuilder(
            builder: (context, setState) => WritingCanvas(
              strokes: List.of(strokes),
              onStroke: (s) => setState(() => strokes.add(s)),
            ),
          ),
        ),
      ),
    ),
  ));
  return strokes;
}

/// Os traços que o quadro está pintando.
List<Stroke> painted(WidgetTester tester) =>
    (tester.widget<CustomPaint>(find.byKey(const ValueKey('writing-ink'))).painter! as InkPainter).strokes;

/// Desenha uma linha de [from] a [to] em passos, com o tipo de ponteiro [kind].
Future<void> drawLine(WidgetTester tester, Offset from, Offset to, {PointerDeviceKind kind = PointerDeviceKind.touch}) async {
  final g = await tester.startGesture(from, kind: kind);
  for (var i = 1; i <= 5; i++) {
    await g.moveTo(Offset.lerp(from, to, i / 5)!, timeStamp: Duration(milliseconds: 20 * i));
    await tester.pump();
  }
  await g.up();
  await tester.pump();
}

void main() {
  testWidgets('REC-02 fim do traço mostra 5 candidatos em ordem', (tester) async {
    // Nesta camada: o traço terminado fica desenhado e é entregue inteiro, na ordem dos pontos.
    for (final (platform, kind) in [
      (TargetPlatform.android, PointerDeviceKind.touch),
      (TargetPlatform.windows, PointerDeviceKind.stylus),
      (TargetPlatform.windows, PointerDeviceKind.mouse),
    ]) {
      await on(platform, () async {
        final strokes = await pumpCanvas(tester);
        final box = tester.getRect(find.byType(WritingCanvas));
        final from = box.topLeft + const Offset(50, 150);
        final to = box.topLeft + const Offset(250, 150);

        // Durante o traço ele já aparece, mas só é entregue ao levantar.
        final g = await tester.startGesture(from, kind: kind);
        await g.moveTo(Offset.lerp(from, to, 0.5)!);
        await tester.pump();
        expect(strokes, isEmpty, reason: '$kind');
        expect(painted(tester), hasLength(1));
        await g.moveTo(to);
        await g.up();
        await tester.pump();

        expect(strokes, hasLength(1), reason: '$kind');
        final points = strokes.single.points;
        expect(points.first.x, closeTo(50, 0.5));
        expect(points.first.y, closeTo(150, 0.5));
        expect(points.last.x, closeTo(250, 0.5));
        expect([for (final p in points) p.x], [...[for (final p in points) p.x]]..sort());
        expect(painted(tester), hasLength(1));
        expect(painted(tester).single.points, points);

        await drawLine(tester, box.topLeft + const Offset(150, 30), box.topLeft + const Offset(150, 270), kind: kind);
        expect(strokes, hasLength(2));
        expect(strokes[1].points.first.y, closeTo(30, 0.5));
        expect(strokes[1].points.last.y, closeTo(270, 0.5));
        expect(strokes[1].points.last.t, greaterThan(strokes[1].points.first.t));
        expect(painted(tester), hasLength(2));
      });
    }
  });

  testWidgets('EDGE-02 toque conta como traço', (tester) async {
    for (final (platform, kind) in [
      (TargetPlatform.android, PointerDeviceKind.touch),
      (TargetPlatform.windows, PointerDeviceKind.stylus),
    ]) {
      await on(platform, () async {
        final strokes = await pumpCanvas(tester);
        final at = tester.getRect(find.byType(WritingCanvas)).topLeft + const Offset(120, 80);

        await tester.tapAt(at, kind: kind);
        await tester.pump();

        expect(strokes, hasLength(1), reason: '$kind');
        expect(strokes.single.points, hasLength(1));
        expect(strokes.single.points.single.x, closeTo(120, 0.5));
        expect(strokes.single.points.single.y, closeTo(80, 0.5));
        expect(painted(tester), hasLength(1));
      });
    }
  });
}
