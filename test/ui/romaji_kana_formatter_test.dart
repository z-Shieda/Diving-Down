import 'package:diving_down/ui/romaji_kana_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TextEditingController> pumpField(WidgetTester tester) async {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: TextField(controller: controller, inputFormatters: const [RomajiKanaFormatter()]),
    ),
  ));
  await tester.tap(find.byType(TextField));
  await tester.pump();
  return controller;
}

/// Digita [letters] uma a uma no fim do campo, como o teclado faz, e devolve
/// o que o campo mostra depois de cada letra.
Future<List<String>> typeLetters(WidgetTester tester, TextEditingController controller, String letters) async {
  final shown = <String>[];
  for (final letter in letters.split('')) {
    await tester.enterText(find.byType(TextField), controller.text + letter);
    await tester.pump();
    shown.add(controller.text);
  }
  return shown;
}

void main() {
  testWidgets('DIG-05 romaji vira hiragana ao digitar', (tester) async {
    final controller = await pumpField(tester);

    expect(await typeLetters(tester, controller, 'kyou'), ['k', 'ky', 'きょ', 'きょう']);
    expect(find.text('きょう'), findsOneWidget);
    expect(controller.selection, const TextSelection.collapsed(offset: 3));

    controller.clear();
    expect(await typeLetters(tester, controller, 'kka'), ['k', 'っk', 'っか']);
    controller.clear();
    expect(await typeLetters(tester, controller, 'kann'), ['k', 'か', 'かn', 'かん']);
    controller.clear();
    expect(await typeLetters(tester, controller, 'ra-'), ['r', 'ら', 'らー']);
    expect(find.text('らー'), findsOneWidget);
  });

  testWidgets('T05 letra que ainda não forma sílaba fica como digitada', (tester) async {
    final controller = await pumpField(tester);
    expect(await typeLetters(tester, controller, 'k'), ['k']);
    expect(find.text('k'), findsOneWidget);
  });

  testWidgets('DIG-06 kana digitado fica igual', (tester) async {
    final controller = await pumpField(tester);

    await tester.enterText(find.byType(TextField), 'きょう');
    await tester.pump();
    expect(controller.text, 'きょう');
    expect(find.text('きょう'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'キョウ');
    await tester.pump();
    expect(controller.text, 'キョウ');
    expect(find.text('キョウ'), findsOneWidget);
  });

  testWidgets('T05 composição ativa do teclado não muda', (tester) async {
    final controller = await pumpField(tester);

    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: 'kyo',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 3),
    ));
    await tester.pump();
    expect(controller.text, 'kyo');

    // Ao confirmar a composição, o campo converte.
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: 'kyo',
      selection: TextSelection.collapsed(offset: 3),
    ));
    await tester.pump();
    expect(controller.text, 'きょ');
  });
}
