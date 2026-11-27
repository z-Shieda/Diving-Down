import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/domain/daily_queue_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/import_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/anki_import_page.dart';
import 'package:diving_down/ui/catalog_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/lobby_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/navigation.dart' show scrollLobbyTo;
import 'anki_import_test.dart' show kana, pick;
import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'home_shell_test.dart' show deckWithCards, on, onBoth;
import 'lessons_page_test.dart' show loadTestPack;

/// Os três botões das boas-vindas.
const welcomeButtons = ['Conteúdo pronto', 'Importar do Anki', 'Criar deck'];

final welcome = find.text('Boas-vindas! Por onde você quer começar?');

/// O botão das boas-vindas com o texto [label].
Finder welcomeButton(String label) =>
    find.descendant(of: find.byKey(const ValueKey('lobby-welcome')), matching: find.text(label));

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-07 engrenagem abre Configurações', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null);

      // No Android a engrenagem está no Início; no Windows, no pé da barra lateral.
      final gear = find.byTooltip('Configurações');
      expect(gear, findsOneWidget);
      if (platform == TargetPlatform.android) {
        expect(find.descendant(of: find.byType(LobbyPage), matching: gear), findsOneWidget);
      }
      await tester.tap(gear);
      await tester.pumpAndSettle();

      expect(find.byType(SettingsPage), findsOneWidget);
    });
  });

  testWidgets('LOBBY-26 sem decks mostra boas-vindas com três botões', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null);

      expect(welcome, findsOneWidget);
      for (final label in welcomeButtons) {
        expect(welcomeButton(label), findsOneWidget, reason: label);
      }
      // No lugar de Hoje e de Meus decks.
      expect(find.text('Hoje'), findsNothing);
      expect(find.byKey(const ValueKey('lobby-total')), findsNothing);
      expect(find.text('Meus decks'), findsNothing);
    });

    // Com um deck, a revisão de hoje no lugar das boas-vindas.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await pumpApp(tester, db, startTab: null);

      expect(welcome, findsNothing);
      expect(find.text('Hoje'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-27 Conteúdo pronto abre o Catálogo', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null);

      await scrollLobbyTo(tester, welcomeButton('Conteúdo pronto'));
      await tester.tap(welcomeButton('Conteúdo pronto'));
      await tester.pump();
      await waitFor(tester, find.text('Kanji básicos'));

      expect(find.byType(CatalogPage), findsOneWidget);
      expect(find.descendant(of: find.byType(AppBar), matching: find.text('Conteúdo pronto')), findsOneWidget);
    });
  });

  testWidgets('LOBBY-28 Importar do Anki abre a escolha do arquivo', (tester) async {
    await onBoth(tester, (platform, db) async {
      final files = pick(kana);
      await pumpApp(tester, db, startTab: null, files: files);

      await scrollLobbyTo(tester, welcomeButton('Importar do Anki'));
      await tester.tap(welcomeButton('Importar do Anki'));
      await tester.pumpAndSettle();

      // O arquivo escolhido no seletor abre a tela de importação do Anki.
      expect(files.opened, 1);
      expect(find.byType(AnkiImportPage), findsOneWidget);
    });
  });

  testWidgets('LOBBY-29 Criar deck abre o formulário', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null);

      await scrollLobbyTo(tester, welcomeButton('Criar deck'));
      await tester.tap(welcomeButton('Criar deck'));
      await tester.pumpAndSettle();

      final form = find.byType(DeckFormDialog);
      expect(form, findsOneWidget);
      expect(find.descendant(of: form, matching: find.text('Criar deck')), findsOneWidget);
      expect(find.descendant(of: form, matching: find.text('Nome')), findsOneWidget);

      // Salvar cria o deck e o Início deixa as boas-vindas.
      await tester.enterText(find.byType(TextField), 'Vazio');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Japonês'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await tester.pumpAndSettle();
      expect(form, findsNothing);
      expect(welcome, findsNothing);
      expect(find.text('Hoje'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-40 carregando mostra indicador', (tester) async {
    await on(TargetPlatform.android, () async {
      final db = openDb();
      final prefs = await SharedPreferences.getInstance();
      // O controller ainda sem carregar, como na abertura do app.
      final controller = DecksController(DeckService(db), ImportService(db), DailyQueueService(db));
      addTearDown(controller.dispose);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LobbyPage(
          controller: controller,
          db: db,
          reading: ReadingSettings(prefs),
          onSelectTab: (_) {},
          onOpenSettings: () {},
          lastLesson: LastLessonStore(db, prefs),
        ),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(welcome, findsNothing);
      expect(find.text('Hoje'), findsNothing);
      expect(find.text('Meus decks'), findsNothing);

      // Terminada a leitura, o indicador dá lugar ao conteúdo.
      await tester.runAsync(controller.load);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(welcome, findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LOBBY-51 Windows mostra a data por extenso', (tester) async {
    DateTime wednesday() => DateTime(2026, 11, 18, 10, 30);
    final header = find.descendant(of: find.byType(AppBar), matching: find.byKey(const ValueKey('lobby-date')));
    String? date() => tester.widget<Text>(header).data;

    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null, now: wednesday);

      if (platform == TargetPlatform.windows) {
        expect(date(), 'Quarta, 18 de novembro');
      } else {
        expect(header, findsNothing);
      }
    });

    // Em inglês.
    await onBoth(tester, (platform, db) async {
      await pumpApp(tester, db, startTab: null, now: wednesday, system: const Locale('en', 'US'));

      if (platform == TargetPlatform.windows) {
        expect(date(), 'Wednesday, November 18');
      } else {
        expect(header, findsNothing);
      }
    });

    // Outro dia da semana, outro nome; o sábado tem acento.
    await on(TargetPlatform.windows, () async {
      await pumpApp(tester, openDb(), startTab: null, now: () => DateTime(2026, 11, 21, 23, 59));
      expect(date(), 'Sábado, 21 de novembro');
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LOBBY-44 LOBBY-46 disposição do Início como as capturas', (tester) async {
    await onBoth(tester, (platform, db) async {
      resetPrefs();
      SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'pack:3'});
      final windows = platform == TargetPlatform.windows;
      tester.view.physicalSize = windows ? const Size(1280, 800) : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (name, cards) in [('Kanji básicos', 3), ('Hiragana', 2), ('Lições', 1), ('Katakana', 0)]) {
        await deckWithCards(db, name, cards);
      }
      await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);
      final kanji = find.byKey(const ValueKey('lobby-kanji'));
      await waitFor(tester, kanji);

      final today = find.byKey(const ValueKey('lobby-total'));
      final activities = find.byKey(const ValueKey('lobby-activities'));
      final continueCard = find.byKey(const ValueKey('lobby-continue'));
      final decks = find.byKey(const ValueKey('lobby-decks'));
      for (final f in [kanji, today, activities, continueCard, decks]) {
        expect(f, findsOneWidget, reason: '$platform: $f');
      }
      Rect at(Finder f) => tester.getRect(f);

      if (windows) {
        // Duas colunas: Hoje, atividades e Meus decks à esquerda; kanji e Continuar à direita.
        for (final left in [today, activities, decks]) {
          expect(at(left).right, lessThan(at(kanji).left), reason: 'coluna esquerda: $left');
        }
        expect(at(continueCard).left, closeTo(at(kanji).left, 1));
        expect(at(today).top, lessThan(at(activities).top));
        expect(at(activities).bottom, lessThanOrEqualTo(at(decks).top));
        expect(at(continueCard).top, greaterThanOrEqualTo(at(kanji).bottom));
        // O kanji começa na altura do cartão Hoje e tudo cabe na janela, sem rolar.
        expect(at(kanji).top, lessThan(at(today).top));
        for (final f in [kanji, today, activities, continueCard, decks]) {
          expect(at(f).bottom, lessThanOrEqualTo(800), reason: 'cabe na janela: $f');
        }
        // A lista de decks: um embaixo do outro.
        expect(tester.getTopLeft(find.text('Hiragana').last).dy,
            greaterThan(tester.getTopLeft(find.text('Kanji básicos').last).dy));
      } else {
        // Uma coluna: kanji, Hoje, atividades, Continuar e Meus decks.
        final order = [kanji, today, activities, continueCard, decks];
        for (var i = 1; i < order.length; i++) {
          expect(at(order[i]).top, greaterThan(at(order[i - 1]).top), reason: 'ordem: ${order[i]}');
        }
        // Na tela do celular tudo aparece sem rolar, como na captura.
        expect(at(decks).top, lessThan(844 - 80));
        // Os decks em cartões lado a lado.
        final first = tester.getTopLeft(find.descendant(of: decks, matching: find.text('Kanji básicos')));
        final second = tester.getTopLeft(find.descendant(of: decks, matching: find.text('Hiragana')));
        expect(second.dy, first.dy);
        expect(second.dx, greaterThan(first.dx));
      }
      await tester.pumpWidget(const SizedBox());
      tester.view.reset();
    });
  });
}
