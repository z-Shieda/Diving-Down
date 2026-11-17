import 'package:diving_down/domain/speech/hearer.dart';
import 'package:diving_down/ui/hearer_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_hearer.dart';

void main() {
  testWidgets('FALA-19 HearerScope entrega o hearer sem ouvir', (tester) async {
    final hearer = FakeHearer([const Heard(['せんせい'])]);
    Hearer? found;
    await tester.pumpWidget(HearerScope(
      hearer: hearer,
      child: MaterialApp(
        home: Builder(builder: (context) {
          found = HearerScope.of(context);
          return const Scaffold(body: Text('先生'));
        }),
      ),
    ));
    await tester.pumpAndSettle();

    expect(found, same(hearer));
    expect(hearer.hears, 0);
    expect(hearer.stops, 0);
  });
}
