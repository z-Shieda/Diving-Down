import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/ui/cards_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/kana_page.dart';
import 'package:diving_down/ui/lessons_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart';
import 'app_harness.dart';
import 'import_export_test.dart' show FakeDeckFiles;
import 'lessons_page_test.dart' show loadTestPack;

const tabLabels = ['Início', 'Decks', 'Kana', 'Lições', 'Escrever'];

/// Deck [name] em japonês com [cards] cartões novos (todos para hoje).
Future<Deck> deckWithCards(AppDatabase db, String name, int cards) async {
  final deck = await DeckService(db).create(name, DeckLanguage.ja);
  for (var i = 0; i < cards; i++) {
    await CardService(db).add(deck.id, '$name $i', 'verso $i', null);
  }
  return deck;
}

/// Abre o app na aba em que ele começa.
Future<void> pumpShell(WidgetTester tester, AppDatabase db, {DeckFiles files = const FilePickerDeckFiles()}) =>
    pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack, files: files);

/// A aba marcada na barra visível.
int selectedTab(WidgetTester tester) {
  final bar = navigationBar().evaluate().single.widget;
  return bar is NavigationBar ? bar.selectedIndex : (bar as NavigationRail).selectedIndex!;
}

/// O total de hoje mostrado no Início.
String? lobbyTotal(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('lobby-total'))).data;

/// O texto mostrado logo depois do nome do deck em Meus decks (o número para hoje),
/// ou nulo quando o deck não aparece na seção.
Future<String?> lobbyDeckDue(WidgetTester tester, String name) async {
  final decks = find.byKey(const ValueKey('lobby-decks'));
  await tester.scrollUntilVisible(decks, 200, scrollable: find.byType(Scrollable).first);
  final texts = [
    for (final r in tester.widgetList<RichText>(
        find.descendant(of: find.byKey(const ValueKey('lobby-decks')), matching: find.byType(RichText))))
      r.text.toPlainText(),
  ];
  await tester.scrollUntilVisible(find.byKey(const ValueKey('lobby-total')), -200, scrollable: find.byType(Scrollable).first);
  final i = texts.indexOf(name);
  return i < 0 || i + 1 >= texts.length ? null : texts[i + 1];
}

/// O app mostra o Início: nome do app no topo e nenhuma outra aba na frente.
void expectHome(WidgetTester tester) {
  expect(find.descendant(of: find.byType(AppBar), matching: find.text('Diving Down')), findsOneWidget);
  expect(find.byType(DecksPage), findsNothing);
  expect(find.byType(KanaPage), findsNothing);
  expect(find.byType(LessonsPage), findsNothing);
  expect(selectedTab(tester), HomeTab.home.index);
}

/// Roda [body] com o app no [platform] e volta ao padrão no fim.
Future<void> on(TargetPlatform platform, Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// Roda [body] no Android e depois no Windows, cada um com banco e app novos.
Future<void> onBoth(WidgetTester tester, Future<void> Function(TargetPlatform platform, AppDatabase db) body) async {
  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    final db = AppDatabase(NativeDatabase.memory());
    try {
      await on(platform, () => body(platform, db));
    } finally {
      await tester.pumpWidget(const SizedBox());
      await db.close();
    }
  }
}

/// Simula o voltar do Android e devolve se o app pediu para fechar.
Future<bool> pressSystemBack(WidgetTester tester) async {
  var closed = false;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'SystemNavigator.pop') closed = true;
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  return closed;
}

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-01 app abre na aba Início', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await pumpShell(tester, db);

      expectHome(tester);
      expect(find.widgetWithText(ListTile, 'Hiragana'), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });

  testWidgets('LOBBY-02 Android mostra barra inferior com as quatro abas em ordem', (tester) async {
    await on(TargetPlatform.android, () async {
      await pumpShell(tester, openDb());

      expect(find.byType(NavigationRail), findsNothing);
      final bar = find.byType(NavigationBar);
      expect(bar, findsOneWidget);
      final labels = [for (final d in tester.widget<NavigationBar>(bar).destinations) (d as NavigationDestination).label];
      expect(labels, tabLabels);
      // Os rótulos aparecem na tela da esquerda para a direita, na base da tela.
      final xs = [for (final label in tabLabels) tester.getCenter(find.descendant(of: bar, matching: find.text(label))).dx];
      expect([...xs]..sort(), xs);
      expect(tester.getBottomLeft(bar).dy, tester.view.physicalSize.height / tester.view.devicePixelRatio);
    });
  });

  testWidgets('LOBBY-03 tocar na aba mostra a tela e marca a aba', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpShell(tester, db);
      final pages = {HomeTab.decks: DecksPage, HomeTab.kana: KanaPage, HomeTab.lessons: LessonsPage};

      for (final tab in [HomeTab.decks, HomeTab.kana, HomeTab.lessons, HomeTab.decks, HomeTab.home]) {
        // Kana lê o catálogo de verdade; a tela aparece antes de terminar.
        await tapTab(tester, tab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(selectedTab(tester), tab.index, reason: tab.name);
        for (final MapEntry(key: other, value: type) in pages.entries) {
          expect(find.byType(type), other == tab ? findsOneWidget : findsNothing, reason: '${tab.name}: $type');
        }
      }
      expectHome(tester);
    });
  });

  testWidgets('LOBBY-04 tela aberta por cima esconde a barra', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await pumpShell(tester, db);
      final bar = platform == TargetPlatform.windows ? find.byType(NavigationRail) : find.byType(NavigationBar);

      // Um deck aberto pela aba Decks.
      await openTab(tester, HomeTab.decks);
      await tester.tap(find.widgetWithText(ListTile, 'Hiragana'));
      await tester.pumpAndSettle();
      expect(find.byType(CardsPage), findsOneWidget);
      expect(bar, findsNothing);

      // A revisão aberta pelo deck.
      await tester.tap(find.text('Revisar'));
      await tester.pumpAndSettle();
      expect(find.text('Mostrar verso'), findsOneWidget);
      expect(bar, findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(bar, findsOneWidget);

      // Uma lição aberta pela aba Lições.
      await openTab(tester, HomeTab.lessons);
      await tester.tap(find.text('Lição 1 - Cumprimentos'));
      await tester.pumpAndSettle();
      expect(find.byType(LessonsPage), findsNothing);
      expect(bar, findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(bar, findsOneWidget);

      // As Configurações abertas pela engrenagem.
      await openSettings(tester);
      expect(find.byType(SettingsPage), findsOneWidget);
      expect(bar, findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(bar, findsOneWidget);
    });
  });

  testWidgets('LOBBY-05 voltar fora do Início leva ao Início', (tester) async {
    await on(TargetPlatform.android, () async {
      await pumpShell(tester, openDb());

      for (final tab in [HomeTab.decks, HomeTab.kana, HomeTab.lessons]) {
        await tapTab(tester, tab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(selectedTab(tester), tab.index);

        final closed = await pressSystemBack(tester);

        expect(closed, isFalse, reason: tab.name);
        expectHome(tester);
      }
    });
  });

  testWidgets('LOBBY-06 voltar no Início fecha o app', (tester) async {
    await on(TargetPlatform.android, () async {
      await pumpShell(tester, openDb());
      expectHome(tester);

      expect(await pressSystemBack(tester), isTrue);
    });
  });

  testWidgets('LOBBY-16 lobby atualiza ao voltar', (tester) async {
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await deckWithCards(db, 'Kanji', 3);
      final other = openDb();
      final exported = await ExportService(other).exportDeck((await deckWithCards(other, 'Katakana', 4)).id);
      final files = FakeDeckFiles()..toOpen = exported;
      await pumpShell(tester, db, files: files);
      expect(lobbyTotal(tester), '5');

      // Revisar: os 2 cartões do Hiragana até "Concluir".
      await openTab(tester, HomeTab.decks);
      await tester.tap(find.widgetWithText(ListTile, 'Hiragana'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Revisar'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 10 && find.text('Sessão encerrada').evaluate().isEmpty; i++) {
        await tester.tap(find.text('Mostrar verso'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bom'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(FilledButton, 'Concluir'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await openTab(tester, HomeTab.home);
      expect(lobbyTotal(tester), '3');
      expect(await lobbyDeckDue(tester, 'Hiragana'), 'em dia');
      expect(await lobbyDeckDue(tester, 'Kanji'), '3 para hoje');

      // Apagar o Kanji.
      await openTab(tester, HomeTab.decks);
      await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Kanji'),
        matching: find.byWidgetPredicate((w) => w is PopupMenuButton),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Apagar'));
      await tester.pumpAndSettle();
      await openTab(tester, HomeTab.home);
      expect(lobbyTotal(tester), '0');
      expect(await lobbyDeckDue(tester, 'Kanji'), isNull);
      expect(await lobbyDeckDue(tester, 'Hiragana'), 'em dia');

      // Importar o Katakana com 4 cartões.
      await openTab(tester, HomeTab.decks);
      await tester.tap(find.byTooltip('Importar'));
      await tester.pumpAndSettle();
      expect(find.text('Deck importado: Katakana'), findsOneWidget);
      await openTab(tester, HomeTab.home);
      expect(lobbyTotal(tester), '4');
      expect(await lobbyDeckDue(tester, 'Katakana'), '4 para hoje');

      // Criar: um deck novo, sem cartões, não muda o total.
      await openTab(tester, HomeTab.decks);
      await tester.tap(find.widgetWithText(FloatingActionButton, 'Criar deck'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Vazio');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Japonês'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Vazio'), findsOneWidget);
      await openTab(tester, HomeTab.home);
      expect(lobbyTotal(tester), '4');
      expect(await lobbyDeckDue(tester, 'Vazio'), 'em dia');

      // Voltar do segundo plano relê os números.
      final katakana = (await tester.runAsync(() => DeckService(db).list()))!.firstWhere((d) => d.name == 'Katakana');
      await tester.runAsync(() => CardService(db).add(katakana.id, 'ン', 'n', null));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(lobbyTotal(tester), '5');
      expect(await lobbyDeckDue(tester, 'Katakana'), '5 para hoje');
    });
  });

  testWidgets('LOBBY-43 Windows mostra barra lateral com engrenagem no pé', (tester) async {
    await on(TargetPlatform.windows, () async {
      await pumpShell(tester, openDb());

      expect(find.byType(NavigationBar), findsNothing);
      final rail = find.byType(NavigationRail);
      expect(rail, findsOneWidget);
      expect(tester.getTopLeft(rail).dx, 0);
      final labels = [for (final d in tester.widget<NavigationRail>(rail).destinations) (d.label as Text).data];
      expect(labels, tabLabels);
      final ys = [for (final label in tabLabels) tester.getCenter(find.descendant(of: rail, matching: find.text(label))).dy];
      expect([...ys]..sort(), ys);

      // Uma engrenagem só, a da barra, abaixo das abas e no pé da janela.
      final gear = find.byTooltip('Configurações');
      expect(gear, findsOneWidget);
      expect(find.descendant(of: rail, matching: gear), findsOneWidget);
      final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getCenter(gear).dy, greaterThan(ys.last));
      expect(tester.getBottomLeft(gear).dy, greaterThan(height - 80));

      await tester.tap(gear);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
    });
  });

  testWidgets('LNX-04 Linux usa a barra lateral', (tester) async {
    await on(TargetPlatform.linux, () async {
      await pumpShell(tester, openDb());

      expect(find.byType(NavigationBar), findsNothing);
      final rail = find.byType(NavigationRail);
      expect(rail, findsOneWidget);
      expect(tester.getTopLeft(rail).dx, 0);
      final labels = [for (final d in tester.widget<NavigationRail>(rail).destinations) (d.label as Text).data];
      expect(labels, tabLabels);
      expect(find.descendant(of: rail, matching: find.byTooltip('Configurações')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
