import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:diving_down/ui/stroke_practice_view.dart';
import 'package:diving_down/ui/writing_canvas.dart';
import 'package:flutter/material.dart' hide Ink;
import 'package:flutter_test/flutter_test.dart';

import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;
import 'stroke_order_page_test.dart' show openOrder;
import 'writing_page_test.dart' show pointerOf;

/// Abre a ordem dos traços de [char] e toca "Praticar".
Future<List<Stroke>> openPractice(WidgetTester tester, TargetPlatform platform, AppDatabase db, String char) async {
  await openOrder(tester, platform, db, char);
  // Espera a tela terminar de entrar.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.text('Praticar'));
  await tester.pumpAndSettle();
  expect(find.byType(StrokePracticeView), findsOneWidget);
  return WritingData.load().strokes.strokesOf(char)!;
}

StrokePracticePainter practice(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(const ValueKey('practice-paint'))).painter! as StrokePracticePainter;

String? message(WidgetTester tester) {
  final f = find.byKey(const ValueKey('practice-message'));
  return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
}

/// Escreve por cima o traço [stroke] do modelo (caixa 0-109), no sentido dele ou ao contrário.
Future<void> trace(WidgetTester tester, TargetPlatform platform, Stroke stroke, {bool reversed = false}) async {
  final r = tester.getRect(find.byType(WritingCanvas));
  final k = r.width / 109;
  final points = reversed ? stroke.points.reversed.toList() : stroke.points;
  Offset at(InkPoint p) => r.topLeft + Offset(p.x * k, p.y * k);
  final g = await tester.startGesture(at(points.first), kind: pointerOf(platform));
  for (final p in points.skip(1)) {
    await g.moveTo(at(p));
  }
  await g.up();
  await tester.pumpAndSettle();
}

/// Um rabisco num canto, longe de qualquer traço.
Future<void> scribble(WidgetTester tester, TargetPlatform platform) async {
  final r = tester.getRect(find.byType(WritingCanvas));
  final g = await tester.startGesture(r.topLeft + Offset(r.width * 0.03, r.height * 0.97), kind: pointerOf(platform));
  await g.moveTo(r.topLeft + Offset(r.width * 0.06, r.height * 0.94));
  await g.moveTo(r.topLeft + Offset(r.width * 0.03, r.height * 0.92));
  await g.up();
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('ORD-04 praticar mostra o modelo apagado', (tester) async {
    await onBoth(tester, (platform, db) async {
      final model = await openPractice(tester, platform, db, '十');

      final p = practice(tester);
      expect(p.strokes, model);
      expect(p.painted, 0);
      expect(p.model.a, lessThan(0.5), reason: 'modelo apagado');
      expect(find.byType(WritingCanvas), findsOneWidget);
      expect(message(tester), isNull);
    });
  });

  testWidgets('ORD-05 traço certo é pintado', (tester) async {
    await onBoth(tester, (platform, db) async {
      final model = await openPractice(tester, platform, db, '日');

      await trace(tester, platform, model[0]);
      expect(practice(tester).painted, 1);
      expect(message(tester), isNull);
      // O traço escrito some; o pintado é o do modelo.
      final ink = tester.widget<CustomPaint>(find.byKey(const ValueKey('writing-ink'))).painter! as InkPainter;
      expect(ink.strokes, isEmpty);

      // O seguinte esperado é o 2: escrever o 1 de novo não pinta.
      await trace(tester, platform, model[0]);
      expect(practice(tester).painted, 1);
      await trace(tester, platform, model[1]);
      expect(practice(tester).painted, 2);
    });
  });

  testWidgets('ORD-06 traço fora da ordem avisa o número', (tester) async {
    await onBoth(tester, (platform, db) async {
      final model = await openPractice(tester, platform, db, '十');

      await trace(tester, platform, model[1]);

      expect(message(tester), 'Fora da ordem: esse é o traço 2.');
      expect(practice(tester).painted, 0);
    });
  });

  testWidgets('ORD-07 sentido invertido avisa', (tester) async {
    await onBoth(tester, (platform, db) async {
      final model = await openPractice(tester, platform, db, '十');

      await trace(tester, platform, model[0], reversed: true);

      expect(message(tester), 'Sentido invertido.');
      expect(practice(tester).painted, 0);
    });
  });

  testWidgets('ORD-08 traço sem casar pede de novo', (tester) async {
    await onBoth(tester, (platform, db) async {
      final model = await openPractice(tester, platform, db, '十');

      await scribble(tester, platform);
      expect(message(tester), 'Tente de novo.');
      expect(practice(tester).painted, 0);

      // O traço certo depois tira o aviso.
      await trace(tester, platform, model[0]);
      expect(message(tester), isNull);
      expect(practice(tester).painted, 1);
    });
  });

  testWidgets('ORD-09 fim da prática mostra Pronto e erros', (tester) async {
    await onBoth(tester, (platform, db) async {
      final model = await openPractice(tester, platform, db, '十');
      await scribble(tester, platform);
      await trace(tester, platform, model[1]);
      await trace(tester, platform, model[0]);
      expect(find.text('Pronto!'), findsNothing);

      await trace(tester, platform, model[1]);

      expect(practice(tester).painted, 2);
      expect(find.text('Pronto!'), findsOneWidget);
      expect(find.text('2 erros'), findsOneWidget);
      expect(message(tester), isNull);

      await tester.tap(find.text('Praticar de novo'));
      await tester.pumpAndSettle();
      expect(practice(tester).painted, 0);
      expect(find.text('Pronto!'), findsNothing);

      await trace(tester, platform, model[0]);
      await trace(tester, platform, model[1]);
      expect(find.text('Pronto!'), findsOneWidget);
      expect(find.text('Nenhum erro'), findsOneWidget);
    });
  });
}
