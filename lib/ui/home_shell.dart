import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/daily_queue_service.dart';
import '../domain/deck_service.dart';
import '../domain/import_service.dart';
import '../domain/lobby_summary.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'decks_page.dart';
import 'kana_page.dart';
import 'lessons_page.dart';
import 'settings_page.dart';

/// As abas da navegação principal, nesta ordem (LOBBY-02, LOBBY-43).
enum HomeTab { home, decks, kana, lessons }

/// AD-012: no Windows a navegação fica numa barra lateral; nos demais, embaixo.
bool get usesSideNavigation => defaultTargetPlatform == TargetPlatform.windows;

/// Moldura do app: abas Início, Decks, Kana e Lições, o voltar do Android e a
/// recarga dos números de hoje (LOBBY-01 a LOBBY-06, LOBBY-16, LOBBY-43).
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.db,
    required this.locale,
    required this.theme,
    required this.reading,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadCatalog = loadBundledCatalog,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
    this.openUrl = openExternalUrl,
  });

  final AppDatabase db;
  final LocaleController locale;
  final ThemeController theme;
  final ReadingSettings reading;
  final LessonPackLoader loadLessonPack;
  final CatalogLoader loadCatalog;
  final DeckFiles files;
  final ApkgRead readApkg;
  final AnkiImportService? ankiImport;
  final DateTime Function() now;
  final Random? random;
  final UrlOpener openUrl;

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  late final controller = DecksController(
    DeckService(widget.db),
    ImportService(widget.db),
    DailyQueueService(widget.db, now: widget.now),
  )..load();

  HomeTab _tab = HomeTab.home;

  /// Decks, Kana e Lições recomeçam a cada entrada, como quando eram abertas
  /// por cima da lista de decks.
  final _entries = {for (final tab in HomeTab.values) tab: 0};
  Timer? _midnight;

  HomeTab get tab => _tab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightReload();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  /// LOBBY-16: o app pode ter ficado em segundo plano na virada do dia.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.load();
      _scheduleMidnightReload();
    }
  }

  /// DAY-09: com o app aberto, a contagem muda à meia-noite.
  void _scheduleMidnightReload() {
    _midnight?.cancel();
    final now = widget.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now) + const Duration(seconds: 1), () {
      controller.load();
      _scheduleMidnightReload();
    });
  }

  /// LOBBY-03: mostra a aba [tab]; LOBBY-16: os números de hoje são relidos.
  void selectTab(HomeTab tab) {
    setState(() {
      if (tab != _tab) _entries[tab] = _entries[tab]! + 1;
      _tab = tab;
    });
    controller.load();
  }

  /// LOBBY-07: as Configurações abertas por cima da moldura.
  Future<void> openSettings() => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SettingsPage(
            locale: widget.locale,
            theme: widget.theme,
            reading: widget.reading,
            loadLessonPack: widget.loadLessonPack,
            loadCatalog: widget.loadCatalog,
          ),
        ),
      );

  Widget _page(HomeTab tab) => switch (tab) {
        HomeTab.home => _HomePlaceholder(shell: this),
        HomeTab.decks => DecksPage(
            key: ValueKey((tab, _entries[tab])),
            db: widget.db,
            locale: widget.locale,
            theme: widget.theme,
            reading: widget.reading,
            loadLessonPack: widget.loadLessonPack,
            loadCatalog: widget.loadCatalog,
            files: widget.files,
            readApkg: widget.readApkg,
            ankiImport: widget.ankiImport,
            now: widget.now,
            random: widget.random,
            openUrl: widget.openUrl,
          ),
        HomeTab.kana => KanaPage(
            key: ValueKey((tab, _entries[tab])),
            db: widget.db,
            reading: widget.reading,
            loadCatalog: widget.loadCatalog,
            now: widget.now,
            random: widget.random,
          ),
        HomeTab.lessons => LessonsPage(
            key: ValueKey((tab, _entries[tab])),
            db: widget.db,
            reading: widget.reading,
            loadPack: widget.loadLessonPack,
            now: widget.now,
            random: widget.random,
            openUrl: widget.openUrl,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = {
      HomeTab.home: (l.navHome, Icons.home_outlined, Icons.home),
      HomeTab.decks: (l.navDecks, Icons.style_outlined, Icons.style),
      HomeTab.kana: (l.kanaTitle, Icons.translate_outlined, Icons.translate),
      HomeTab.lessons: (l.lessonsTitle, Icons.menu_book_outlined, Icons.menu_book),
    };
    final pages = IndexedStack(
      index: _tab.index,
      // Os botões flutuantes das abas escondidas não entram na animação de tela.
      children: [for (final tab in HomeTab.values) HeroMode(enabled: tab == _tab, child: _page(tab))],
    );
    // LOBBY-05, LOBBY-06: fora do Início o voltar leva ao Início; no Início, fecha.
    return PopScope(
      canPop: _tab == HomeTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) selectTab(HomeTab.home);
      },
      // Sem Scaffold em volta: o Scaffold de cada aba mostra os avisos de
      // rodapé e sobe o botão flutuante como antes.
      child: usesSideNavigation
          ? Material(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) => selectTab(HomeTab.values[i]),
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final (label, icon, selected) in labels.values)
                        NavigationRailDestination(
                          icon: Icon(icon),
                          selectedIcon: Icon(selected),
                          label: Text(label),
                        ),
                    ],
                    // LOBBY-43: a engrenagem fica no pé da barra lateral.
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: IconButton(
                            icon: const Icon(Icons.settings_outlined),
                            tooltip: l.settings,
                            onPressed: openSettings,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: pages),
                ],
              ),
            )
          : Material(
              child: Column(
                children: [
                  Expanded(child: MediaQuery.removePadding(context: context, removeBottom: true, child: pages)),
                  NavigationBar(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) => selectTab(HomeTab.values[i]),
                    destinations: [
                      for (final (label, icon, selected) in labels.values)
                        NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

/// Início provisório até a página do lobby: nome do app, engrenagem fora do
/// Windows e o total de hoje.
class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder({required this.shell});

  final HomeShellState shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          if (!usesSideNavigation)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: l.settings,
              onPressed: shell.openSettings,
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: shell.controller,
        builder: (context, _) {
          final decks = shell.controller.decks;
          if (decks == null) return const Center(child: CircularProgressIndicator());
          final total = LobbySummary(decks, shell.controller.dueToday).totalToday;
          return ListTile(
            title: Text(l.lobbyToday),
            trailing: Text('$total', key: const ValueKey('lobby-total')),
          );
        },
      ),
    );
  }
}
