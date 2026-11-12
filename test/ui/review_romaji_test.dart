import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

/// Revisão de um deck com um cartão 水 de leitura [reading], já com o verso à mostra.
Future<void> reviewCard(WidgetTester tester, String? reading, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final db = openDb();
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  await CardService(db).add(deck.id, '水', 'água', reading);
  await pumpApp(tester, db);
  await tester.tap(find.widgetWithText(ListTile, 'Japonês N5'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Mostrar verso'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('READ-06 revisão mostra romaji da leitura', (tester) async {
    await reviewCard(tester, 'みず');

    expect(find.text('水'), findsOneWidget);
    expect(find.text('água'), findsOneWidget);
    expect(find.text('みず'), findsOneWidget);
    expect(find.text('mizu'), findsOneWidget);
    expect(find.text('Toque para ver a leitura'), findsNothing);
  });

  testWidgets('READ-06 revisão calcula o romaji de katakana e de sílabas compostas', (tester) async {
    await reviewCard(tester, 'コーヒー');

    expect(find.text('コーヒー'), findsOneWidget);
    expect(find.text('koohii'), findsOneWidget);
  });

  testWidgets('READ-06 leitura com letras não ganha romaji', (tester) async {
    await reviewCard(tester, 'mizu');

    expect(find.text('mizu'), findsOneWidget, reason: 'a leitura aparece como está, uma vez só');
    expect(find.text('Toque para ver a leitura'), findsNothing);
  });

  testWidgets('READ-06 leitura com kanji e kana não ganha romaji', (tester) async {
    await reviewCard(tester, '水みず');

    expect(find.text('水みず'), findsOneWidget);
    expect(find.textContaining('mizu'), findsNothing);
  });

  testWidgets('READ-01 esconder romaji na revisão', (tester) async {
    await reviewCard(tester, 'みず', prefs: {'reading_show_romaji': false});

    expect(find.text('みず'), findsOneWidget);
    expect(find.text('mizu'), findsNothing);
    expect(find.text('Toque para ver a leitura'), findsOneWidget);

    await tester.tap(find.text('みず'));
    await tester.pumpAndSettle();

    expect(find.text('mizu'), findsOneWidget);
    expect(find.text('Toque para ver a leitura'), findsNothing);
  });

  testWidgets('READ-02 esconder kana na revisão', (tester) async {
    await reviewCard(tester, 'みず', prefs: {'reading_show_kana': false});

    expect(find.text('水'), findsOneWidget);
    expect(find.text('água'), findsOneWidget);
    expect(find.text('みず'), findsNothing);
    expect(find.text('mizu'), findsNothing);
    expect(find.text('Toque para ver a leitura'), findsOneWidget);

    await tester.tap(find.text('Toque para ver a leitura'));
    await tester.pumpAndSettle();

    expect(find.text('みず'), findsOneWidget);
    expect(find.text('mizu'), findsOneWidget);
  });
}
