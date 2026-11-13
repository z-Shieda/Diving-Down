import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// O ListTile da fonte [name] na tela de créditos.
Finder sourceTile(String name) => find.ancestor(of: find.text(name), matching: find.byType(ListTile));

void main() {
  setUp(resetPrefs);

  testWidgets('CRED-01 créditos listam KANJIDIC, JMdict e Tatoeba', (tester) async {
    await pumpApp(tester, openDb());
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Créditos'), 100);
    await tester.tap(find.text('Créditos'));
    await tester.pump();
    // Os assets são lidos de verdade, fora do relógio falso.
    for (var i = 0; i < 50 && find.text('KANJIDIC (EDRDG)').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    final kanjidic = sourceTile('KANJIDIC (EDRDG)');
    expect(kanjidic, findsOneWidget);
    expect(find.descendant(of: kanjidic, matching: find.text('Licença: CC BY-SA 4.0')), findsOneWidget);
    expect(find.descendant(of: kanjidic, matching: find.text('https://www.edrdg.org/wiki/index.php/KANJIDIC_Project')),
        findsOneWidget);

    // JMdict aparece uma vez só, mesmo estando nas lições e no catálogo.
    expect(find.text('JMdict (EDRDG)'), findsOneWidget);
    final jmdict = sourceTile('JMdict (EDRDG)');
    expect(find.descendant(of: jmdict, matching: find.text('Licença: CC BY-SA 4.0')), findsOneWidget);
    expect(
      find.descendant(
          of: jmdict, matching: find.text('https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project')),
      findsOneWidget,
    );

    expect(find.text('Tatoeba'), findsOneWidget);
    final tatoeba = sourceTile('Tatoeba');
    expect(find.descendant(of: tatoeba, matching: find.text('Licença: CC BY 2.0 FR')), findsOneWidget);
    expect(find.descendant(of: tatoeba, matching: find.text('https://tatoeba.org')), findsOneWidget);

    expect(find.text('Licença: CC BY-SA 4.0'), findsNWidgets(2));
  });
}
