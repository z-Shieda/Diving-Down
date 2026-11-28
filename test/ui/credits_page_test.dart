import 'package:diving_down/ui/credits_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;

/// O ListTile da fonte [name] na tela de créditos.
Finder sourceTile(String name) => find.ancestor(of: find.text(name), matching: find.byType(ListTile));

void main() {
  setUp(resetPrefs);

  testWidgets('CRED-01 créditos listam KANJIDIC, JMdict e Tatoeba', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Créditos'), 100);
    await tester.ensureVisible(find.text('Créditos'));
    await tester.pumpAndSettle();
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

    // KANJIDIC, JMdict e o KANJIDIC2 da escrita (NAV-03).
    expect(find.text('Licença: CC BY-SA 4.0'), findsNWidgets(3));
  });

  testWidgets('NAV-03 créditos com KanjiVG KANJIDIC2 e JMdict', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db);
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Créditos'), 100);
      await tester.ensureVisible(find.text('Créditos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Créditos'));
      await tester.pump();
      for (var i = 0; i < 80 && find.text('KanjiVG').evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      final list = find.descendant(of: find.byType(CreditsPage), matching: find.byType(Scrollable)).first;
      final kanjivg = sourceTile('KanjiVG');
      await tester.scrollUntilVisible(kanjivg, 100, scrollable: list);
      expect(kanjivg, findsOneWidget);
      expect(find.descendant(of: kanjivg, matching: find.text('Licença: CC BY-SA 3.0')), findsOneWidget);
      expect(find.descendant(of: kanjivg, matching: find.text('https://kanjivg.tagaini.net')), findsOneWidget);

      final kanjidic2 = sourceTile('KANJIDIC2 (EDRDG)');
      await tester.scrollUntilVisible(kanjidic2, 100, scrollable: list);
      expect(kanjidic2, findsOneWidget);
      expect(find.descendant(of: kanjidic2, matching: find.text('Licença: CC BY-SA 4.0')), findsOneWidget);

      // O JMdict da escrita não repete o das lições.
      await tester.scrollUntilVisible(find.text('JMdict (EDRDG)'), -100, scrollable: list);
      expect(find.text('JMdict (EDRDG)'), findsOneWidget);
    });
  });
}
