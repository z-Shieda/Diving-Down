import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart';
import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'home_shell_test.dart' show deckWithCards, onBoth;
import 'lessons_page_test.dart' show loadTestPack;

/// Brilho do tema aplicado na tela em que [screenText] aparece.
Brightness brightnessOn(WidgetTester tester, String screenText) =>
    Theme.of(tester.element(find.text(screenText))).brightness;

Future<void> choose(WidgetTester tester, String option) async {
  await tester.tap(find.text(option));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// A cor que pinta o fundo de [target]: a do Material opaco mais próximo.
Color backgroundOf(WidgetTester tester, Finder target) {
  final materials = find.ancestor(of: target, matching: find.byType(Material)).evaluate();
  return materials
      .map((e) => e.widget as Material)
      .where((m) => m.type != MaterialType.transparency && m.color != null && m.color!.a > 0)
      .first
      .color!;
}

void expectDarkBackground(WidgetTester tester, Finder target, String where) {
  final color = backgroundOf(tester, target);
  expect(color.a, 1.0, reason: where);
  expect(color.computeLuminance(), lessThan(0.2), reason: '$where: $color');
}

Finder inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

/// As cores de um tema, tiradas das capturas da 014.
typedef Palette = ({int bg, int card, int border, int tile, int primary, int ink, int track});

const lightPalette = (
  bg: 0xFFFBF7F0,
  card: 0xFFFFFFFF,
  border: 0xFFEADFCF,
  tile: 0xFFF3E9DA,
  primary: 0xFFC2410C,
  ink: 0xFF231F1A,
  track: 0xFFEFE4D3,
);
const darkPalette = (
  bg: 0xFF1A1612,
  card: 0xFF241E18,
  border: 0xFF3A3128,
  tile: 0xFF2C241C,
  primary: 0xFFEE7F3E,
  ink: 0xFFF7F1E8,
  track: 0xFF3A3128,
);

/// O Início pintado com [p]: fundo, cartões, atalhos, "Revisar", barra e kanji.
Future<void> expectLobbyColors(WidgetTester tester, TargetPlatform platform, Palette p, String where) async {
  final glyph = find.byKey(const ValueKey('lobby-kanji-glyph'));
  await scrollLobbyTo(tester, glyph);
  final theme = Theme.of(tester.element(glyph));
  expect(theme.scaffoldBackgroundColor, Color(p.bg), reason: '$where: fundo');
  expect(theme.colorScheme.surface, Color(p.bg), reason: '$where: superfície');
  expect(backgroundOf(tester, glyph), Color(p.card), reason: '$where: cartão do kanji');
  final card = tester.widget<Material>(
    find.descendant(of: find.byKey(const ValueKey('lobby-kanji')), matching: find.byType(Material)).first,
  );
  expect((card.shape! as RoundedRectangleBorder).side.color, Color(p.border), reason: '$where: borda do cartão');
  final glyphStyle = tester.widget<Text>(glyph).style!;
  expect(glyphStyle.color, Color(p.ink), reason: '$where: tinta do kanji');
  expect(glyphStyle.fontFamily, platform == TargetPlatform.windows ? 'Yu Mincho' : 'serif', reason: where);

  await scrollLobbyTo(tester, find.text('Revisar'));
  expect(backgroundOf(tester, find.text('Revisar')), Color(p.primary), reason: '$where: Revisar');
  final bar = find.byKey(const ValueKey('lobby-progress'));
  expect(ProgressIndicatorTheme.of(tester.element(bar)).linearTrackColor, Color(p.track), reason: '$where: trilho');
  expect(Theme.of(tester.element(bar)).colorScheme.primary, Color(p.primary), reason: '$where: barra do dia');

  final lessons = find.descendant(of: find.byKey(const ValueKey('lobby-activities')), matching: find.text('Lições'));
  await scrollLobbyTo(tester, lessons);
  expect(backgroundOf(tester, lessons), Color(p.tile), reason: '$where: atalho');
}

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-44 tema claro e escuro usam as cores das capturas', (tester) async {
    await onBoth(tester, (platform, db) async {
      resetPrefs();
      // Janela de desktop no Windows, como na disposição do Início (LOBBY-44/46).
      if (platform == TargetPlatform.windows) {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }
      await deckWithCards(db, 'Hiragana', 2);
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);
      await waitFor(tester, find.byKey(const ValueKey('lobby-kanji')));

      // O padrão é o escuro (THEME-01).
      await expectLobbyColors(tester, platform, darkPalette, 'escuro');

      // Escolher Claro nas Configurações pinta o Início de papel.
      await openSettings(tester);
      await choose(tester, 'Claro');
      await goBack(tester);
      await expectLobbyColors(tester, platform, lightPalette, 'claro');
    });
  });

  testWidgets('THEME-01 sem escolha abre escuro', (tester) async {
    // O sistema em modo claro não muda o padrão do app.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpApp(tester, openDb());

    expect(brightnessOn(tester, 'Meus decks'), Brightness.dark);
  });

  testWidgets('THEME-02 escolher Claro muda na hora', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);
    expect(brightnessOn(tester, 'Configurações'), Brightness.dark);

    await choose(tester, 'Claro');

    expect(brightnessOn(tester, 'Configurações'), Brightness.light);
    await goBack(tester);
    await openTab(tester, HomeTab.decks);
    expect(brightnessOn(tester, 'Meus decks'), Brightness.light);
  });

  testWidgets('THEME-03 escolher Escuro muda na hora', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);
    await choose(tester, 'Claro');
    expect(brightnessOn(tester, 'Configurações'), Brightness.light);

    await choose(tester, 'Escuro');

    expect(brightnessOn(tester, 'Configurações'), Brightness.dark);
    await goBack(tester);
    await openTab(tester, HomeTab.decks);
    expect(brightnessOn(tester, 'Meus decks'), Brightness.dark);
  });

  testWidgets('THEME-04 tema fica guardado ao reabrir', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    await openSettings(tester);
    await choose(tester, 'Claro');

    // Reabrir: app novo, mesmo aparelho.
    await tester.pumpWidget(const SizedBox());
    await db.close();
    final reopened = openDb();
    await pumpApp(tester, reopened);
    expect(brightnessOn(tester, 'Meus decks'), Brightness.light);

    // E a volta para Escuro também fica guardada.
    await openSettings(tester);
    await choose(tester, 'Escuro');
    await tester.pumpWidget(const SizedBox());
    await reopened.close();
    await pumpApp(tester, openDb());
    expect(brightnessOn(tester, 'Meus decks'), Brightness.dark);
  });

  testWidgets('THEME-05 aviso de rodapé usa fundo escuro', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await pumpApp(tester, db);
    await tester.tap(find.text('Japonês N5'));
    await tester.pumpAndSettle();

    // Deck sem cartões: "Revisar" mostra o aviso de rodapé.
    await tester.tap(find.text('Revisar'));
    await tester.pumpAndSettle();

    const message = 'Este deck não tem cartões.';
    expect(find.byType(SnackBar), findsOneWidget);
    expectDarkBackground(tester, find.text(message), 'aviso de rodapé');
    final text = DefaultTextStyle.of(tester.element(find.text(message))).style.color!;
    expect(text.computeLuminance(), greaterThan(0.5), reason: 'texto do aviso: $text');
  });

  testWidgets('THEME-05 telas usam fundo escuro', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await CardService(db).add(deck.id, '漢字', 'kanji', null);
    await pumpApp(tester, db);

    // Lista de decks.
    expectDarkBackground(tester, find.text('Japonês N5'), 'lista de decks');
    expectDarkBackground(tester, find.text('Meus decks'), 'barra da lista de decks');

    // Menu ⋮ e o formulário que ele abre.
    await tester.tap(find.byWidgetPredicate((w) => w is PopupMenuButton));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, find.text('Renomear'), 'menu do deck');
    await tester.tap(find.text('Renomear'));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, inDialog('Renomear deck'), 'formulário de renomear');
    await tester.tap(inDialog('Cancelar'));
    await tester.pumpAndSettle();

    // Formulário do limite de novos.
    await tester.tap(find.byWidgetPredicate((w) => w is PopupMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cartões novos por dia'));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, inDialog('Limite de cartões novos'), 'formulário do limite');
    await tester.tap(inDialog('Cancelar'));
    await tester.pumpAndSettle();

    // Formulário de criar deck.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, inDialog('Nome'), 'formulário de deck');
    await tester.tap(inDialog('Cancelar'));
    await tester.pumpAndSettle();

    // Configurações.
    await openSettings(tester);
    expectDarkBackground(tester, find.text('Idioma da interface'), 'configurações');
    await goBack(tester);
    await openTab(tester, HomeTab.decks);

    // Cartões e o formulário de cartão.
    await tester.tap(find.text('Japonês N5'));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, find.text('漢字'), 'lista de cartões');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, inDialog('Frente'), 'formulário de cartão');
    await tester.tap(inDialog('Cancelar'));
    await tester.pumpAndSettle();

    // Revisão.
    await tester.tap(find.text('Revisar'));
    await tester.pumpAndSettle();
    expectDarkBackground(tester, find.text('漢字'), 'revisão');
    expectDarkBackground(tester, find.text('Revisar'), 'barra da revisão');

    // Nenhuma tela fixa um fundo branco no código.
    for (final file in Directory('lib/ui').listSync().whereType<File>()) {
      expect(file.readAsStringSync(), isNot(contains('Colors.white')), reason: file.path);
    }
  });
}
