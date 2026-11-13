import 'dart:io';

import 'package:diving_down/domain/kana/kana_status.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/kana_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'kana_page_test.dart' show chooseSource;

/// Toca em "Kana" (tooltip [tooltip]) na lista de decks e espera a tela.
Future<void> tapKanaButton(WidgetTester tester, {String tooltip = 'Kana'}) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pump();
  await waitFor(tester, find.byType(SegmentedButton<KanaSource>));
}

/// Conta toda tentativa de abrir uma conexão HTTP e a recusa.
class NoNetwork extends HttpOverrides {
  int attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw const SocketException('sem rede no teste');
  }
}

/// Instala [NoNetwork] durante o teste.
NoNetwork withoutNetwork() {
  final previous = HttpOverrides.current;
  final overrides = NoNetwork();
  HttpOverrides.global = overrides;
  addTearDown(() => HttpOverrides.global = previous);
  return overrides;
}

void main() {
  setUp(resetPrefs);

  testWidgets('NAV-01 botão Kana abre a tela com Hiragana selecionada', (tester) async {
    await pumpApp(tester, openDb());
    expect(find.byType(KanaPage), findsNothing);

    await tapKanaButton(tester);

    expect(find.byType(KanaPage), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Kana')), findsOneWidget);
    final tabs = find.byType(TabBar);
    expect(find.descendant(of: tabs, matching: find.text('Hiragana')), findsOneWidget);
    expect(find.descendant(of: tabs, matching: find.text('Katakana')), findsOneWidget);
    expect(tester.widget<TabBar>(tabs).controller!.index, 0);
    expect(find.text('O deck Hiragana ainda não foi adicionado'), findsOneWidget);
  });

  testWidgets('DECK-02 deck adicionado na tela de kana aparece na lista ao voltar', (tester) async {
    await pumpApp(tester, openDb());
    await tapKanaButton(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Adicionar deck'));
    await tester.pump();
    await waitFor(tester, find.text('Revisar deck'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(KanaPage), findsNothing);
    expect(find.descendant(of: find.byType(DecksPage), matching: find.text('Hiragana')), findsOneWidget);
  });

  testWidgets('NAV-02 tela de kana em inglês usa os textos do arquivo en', (tester) async {
    await pumpApp(tester, openDb(), system: const Locale('en', 'US'));

    await tapKanaButton(tester);

    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Kana')), findsOneWidget);
    for (final text in [
      'Hiragana',
      'Katakana',
      'Combined',
      'Review',
      'Quiz',
      'Overall',
      'Basic',
      'With ゛ and ゜',
      'Combinations',
      'Extras',
      'The Hiragana deck has not been added yet',
      'Add deck',
      '0 learned · 0 learning · of 105',
      '0 learned · 0 learning · of 46',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('Somados'), findsNothing);
    expect(find.text('Adicionar deck'), findsNothing);
  });

  testWidgets('NAV-03 tela de kana sem rede', (tester) async {
    final network = withoutNetwork();
    await pumpApp(tester, openDb());

    await tapKanaButton(tester);
    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
    await tester.pumpAndSettle();
    await chooseSource(tester, 'Revisão');
    await tester.tap(find.widgetWithText(FilledButton, 'Adicionar deck'));
    await tester.pump();
    await waitFor(tester, find.text('Revisar deck'));

    expect(find.text('ア'), findsWidgets);
    expect(tester.takeException(), isNull);
    expect(network.attempts, 0);
  });
}
