import 'package:diving_down/data/database.dart';
import 'package:diving_down/ui/stroke_order_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;
import 'kanji_info_sheet_test.dart' show chooseAndOpen, inSheet;
import 'writing_page_test.dart';

/// Escreve [char], abre a tradução e toca "Ordem dos traços"; a animação começa.
Future<void> openOrder(WidgetTester tester, TargetPlatform platform, AppDatabase db, String char) async {
  await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => [char]));
  await chooseAndOpen(tester, platform, char);
  await tester.tap(inSheet(find.text('Ordem dos traços')));
  await tester.pump();
  expect(find.byType(StrokeOrderPage), findsOneWidget);
}

/// Quantos traços estão desenhados (2,5 = dois e metade do terceiro).
double progress(WidgetTester tester) =>
    (tester.widget<CustomPaint>(find.byKey(const ValueKey('stroke-order-paint'))).painter! as StrokeOrderPainter).progress;

Finder number(int n) => find.byKey(ValueKey('stroke-number-$n'));

String? step(WidgetTester tester) {
  final f = find.byKey(const ValueKey('stroke-step'));
  return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pump();
}

void main() {
  setUp(resetPrefs);

  testWidgets('ORD-01 animação traço a traço numerada', (tester) async {
    await onBoth(tester, (platform, db) async {
      await openOrder(tester, platform, db, '十');
      final model = WritingData.load().strokes.strokesOf('十')!;

      await tester.pump(const Duration(milliseconds: 350));
      expect(progress(tester), inExclusiveRange(0, 1));
      expect(number(1), findsOneWidget);
      expect(number(2), findsNothing);

      await tester.pump(StrokeOrderPage.perStroke);
      expect(progress(tester), inExclusiveRange(1, 2));
      expect(number(2), findsOneWidget);

      await tester.pumpAndSettle();
      expect(progress(tester), 2);
      // Cada número fica no começo do seu traço do KanjiVG: o 1 é o horizontal, o 2 o vertical.
      final board = tester.getRect(find.byType(StrokeOrderBoard));
      final scale = board.width / 109;
      for (final n in [1, 2]) {
        final start = model[n - 1].points.first;
        final at = tester.getTopLeft(number(n));
        expect(at.dx, closeTo(board.left + start.x * scale - 18, 1), reason: '$n');
        expect(at.dy, closeTo(board.top + start.y * scale - 18, 1), reason: '$n');
      }
      expect(tester.getTopLeft(number(1)).dx, lessThan(tester.getTopLeft(number(2)).dx));
      expect(tester.getTopLeft(number(1)).dy, greaterThan(tester.getTopLeft(number(2)).dy));
    });
  });

  testWidgets('ORD-02 repetir recomeça a animação', (tester) async {
    await onBoth(tester, (platform, db) async {
      await openOrder(tester, platform, db, '十');
      await tester.pumpAndSettle();
      expect(progress(tester), 2);

      await tapText(tester, 'Repetir');
      await tester.pump(const Duration(milliseconds: 100));
      expect(progress(tester), inExclusiveRange(0, 0.5));
      expect(number(2), findsNothing);

      // Também depois do passo a passo.
      await tester.pumpAndSettle();
      await tapText(tester, 'Anterior');
      expect(step(tester), '1 de 2');
      await tapText(tester, 'Repetir');
      await tester.pump(const Duration(milliseconds: 100));
      expect(step(tester), isNull);
      expect(progress(tester), inExclusiveRange(0, 0.5));
      await tester.pumpAndSettle();
      expect(progress(tester), 2);
    });
  });

  testWidgets('ORD-03 próximo e anterior com contagem', (tester) async {
    await onBoth(tester, (platform, db) async {
      await openOrder(tester, platform, db, '日');
      await tester.pump(const Duration(milliseconds: 1500));
      final at = progress(tester);
      expect(at, inExclusiveRange(1, 3));

      await tapText(tester, 'Próximo');
      final shown = at.floor() + 1;
      expect(step(tester), '$shown de 4');
      expect(progress(tester), shown);
      // A animação parou.
      await tester.pump(const Duration(seconds: 3));
      expect(progress(tester), shown);

      await tapText(tester, 'Próximo');
      await tapText(tester, 'Próximo');
      expect(step(tester), '4 de 4');
      expect(progress(tester), 4);
      expect(number(4), findsOneWidget);

      await tapText(tester, 'Anterior');
      await tapText(tester, 'Anterior');
      expect(step(tester), '2 de 4');
      expect(progress(tester), 2);
      expect(number(2), findsOneWidget);
      expect(number(3), findsNothing);

      await tapText(tester, 'Anterior');
      await tapText(tester, 'Anterior');
      expect(step(tester), '1 de 4');
      expect(progress(tester), 1);
    });
  });
}
