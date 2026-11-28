import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/database.dart' hide StudyDays;
import '../data/last_lesson_store.dart';
import '../data/notifier.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/daily_queue_service.dart';
import '../domain/deck_service.dart';
import '../domain/import_service.dart';
import '../domain/stats/reminder_sync.dart';
import '../domain/stats/study_days.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'app_sync.dart';
import 'data_revision.dart';
import 'decks_page.dart';
import 'kana_page.dart';
import 'lessons_page.dart';
import 'lobby_page.dart';
import 'platform_kind.dart';
import 'settings_page.dart';
import 'writing_page.dart';

/// As abas da navegação principal, nesta ordem (LOBBY-02, LOBBY-43); Escrever depois de Lições (NAV-01).
enum HomeTab { home, decks, kana, lessons, writing }

/// AD-012: no PC (Windows e Linux) a navegação fica numa barra lateral; no Android, embaixo.
bool get usesSideNavigation => isDesktop(defaultTargetPlatform);

/// Moldura do app: abas Início, Decks, Kana e Lições, o voltar do Android e a
/// recarga dos números de hoje (LOBBY-01 a LOBBY-06, LOBBY-16, LOBBY-43).
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.db,
    required this.locale,
    required this.theme,
    required this.reading,
    required this.writing,
    required this.lastLesson,
    required this.reminder,
    required this.notifier,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadWriting = loadBundledWritingKit,
    this.loadCatalog = loadBundledCatalog,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
    this.openUrl = openExternalUrl,
    this.sync,
  });

  final AppDatabase db;
  final LocaleController locale;
  final ThemeController theme;
  final ReadingSettings reading;
  final WritingSettings writing;
  final LastLessonStore lastLesson;
  final ReminderSettings reminder;
  final Notifier notifier;
  final LessonPackLoader loadLessonPack;
  final WritingKitLoader loadWriting;
  final CatalogLoader loadCatalog;
  final DeckFiles files;
  final ApkgRead readApkg;
  final AnkiImportService? ankiImport;
  final DateTime Function() now;
  final Random? random;
  final UrlOpener openUrl;

  /// Sincronização (004): a seção nas Configurações.
  final AppSync? sync;

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> with WidgetsBindingObserver, ReloadOnSync {
  /// SYNC-05: Início e Decks leem do mesmo controlador.
  @override
  void reloadData() => controller.load();

  late final controller = DecksController(
    DeckService(widget.db),
    ImportService(widget.db),
    DailyQueueService(widget.db, now: widget.now),
    studyDays: StudyDays(widget.db, now: widget.now),
  )..load();

  /// Os avisos do lembrete diário, recalculados pela configuração e pelo estudo de hoje (LEMB-03 a LEMB-08).
  late final reminderSync = ReminderSync(
    config: widget.reminder,
    studyDays: StudyDays(widget.db, now: widget.now),
    notifier: widget.notifier,
    now: widget.now,
  );

  HomeTab _tab = HomeTab.home;

  /// Kana e Lições recomeçam a cada entrada, como quando eram abertas por cima
  /// da lista de decks.
  final _entries = {for (final tab in HomeTab.values) tab: 0};
  Timer? _midnight;
  StreamSubscription<void>? _notificationTaps;
  StreamSubscription<void>? _studyWrites;
  Future<void>? _reminderRun;
  bool _reminderAgain = false;

  HomeTab get tab => _tab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightReload();
    // LEMB-08, LEMB-10: ao abrir, os avisos são refeitos; a tradução só existe depois do primeiro quadro.
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshReminder());
    // LEMB-09: o toque na notificação leva ao Início, com o app aberto ou aberto por ele.
    _notificationTaps = widget.notifier.taps.listen((_) => _openHomeFromNotification());
    // LEMB-08: estudar em qualquer aba ou tela, com o app aberto, tira o aviso de hoje.
    final db = widget.db;
    _studyWrites = db
        .tableUpdates(TableUpdateQuery.onAllTables([
          db.reviews,
          db.completedLessons,
          db.kanaQuizAttempts,
          db.writtenKanji,
          db.writtenSentences,
          db.studyDays,
        ]))
        .listen((_) => _refreshReminder());
    // SYNC-01, CONN-05: ao abrir, continua conectado sem login e sincroniza.
    // SPEC_DEVIATION: o pedido fica aqui, não no main.dart (design "Controle").
    // Reason: o main.dart só monta o app; aqui o widget test abre o app e vê a sincronização.
    final sync = widget.sync?.controller;
    if (sync != null) sync.restore().then((_) => sync.request());
    widget.notifier.launchedFromNotification().then((launched) {
      if (launched) _openHomeFromNotification();
    });
  }

  /// LEMB-09: fecha as telas abertas por cima e mostra o Início.
  void _openHomeFromNotification() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    selectTab(HomeTab.home);
  }

  /// Refaz os avisos do lembrete na língua da interface (LEMB-07, LEMB-08). Um pedido durante
  /// outro refaz depois dele, para dois agendamentos não se misturarem.
  void _refreshReminder() {
    if (_reminderRun != null) {
      _reminderAgain = true;
      return;
    }
    _reminderRun = _runReminder();
  }

  Future<void> _runReminder() async {
    do {
      _reminderAgain = false;
      if (!mounted) break;
      final l = AppLocalizations.of(context);
      reminderSync
        ..title = l.appTitle
        ..body = l.reminderNotificationBody;
      await reminderSync.refresh();
    } while (_reminderAgain);
    _reminderRun = null;
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _notificationTaps?.cancel();
    _studyWrites?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  /// LOBBY-16: o app pode ter ficado em segundo plano na virada do dia.
  /// LEMB-08: na volta e na ida para o segundo plano, o aviso de hoje sai se já estudou.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.load();
      _scheduleMidnightReload();
    }
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) _refreshReminder();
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
    // LEMB-08: na volta ao Início, depois de estudar, o aviso de hoje sai.
    if (tab == HomeTab.home) _refreshReminder();
  }

  /// LOBBY-07: as Configurações abertas por cima da moldura.
  Future<void> openSettings() => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SettingsPage(
            locale: widget.locale,
            theme: widget.theme,
            reading: widget.reading,
            reminder: widget.reminder,
            reminderSync: reminderSync,
            notifier: widget.notifier,
            loadLessonPack: widget.loadLessonPack,
            loadCatalog: widget.loadCatalog,
            sync: widget.sync?.controller,
            syncClouds: widget.sync?.clouds ?? const [],
            cancelSyncConnect: widget.sync?.cancelConnect,
          ),
        ),
      );

  Widget _page(HomeTab tab) => switch (tab) {
        HomeTab.home => LobbyPage(
            controller: controller,
            db: widget.db,
            reading: widget.reading,
            onSelectTab: selectTab,
            onOpenSettings: openSettings,
            lastLesson: widget.lastLesson,
            loadLessonPack: widget.loadLessonPack,
            loadCatalog: widget.loadCatalog,
            writing: widget.writing,
            loadWriting: widget.loadWriting,
            files: widget.files,
            readApkg: widget.readApkg,
            ankiImport: widget.ankiImport,
            now: widget.now,
            random: widget.random,
          ),
        HomeTab.decks => DecksPage(
            controller: controller,
            db: widget.db,
            reading: widget.reading,
            loadLessonPack: widget.loadLessonPack,
            loadCatalog: widget.loadCatalog,
            files: widget.files,
            readApkg: widget.readApkg,
            ankiImport: widget.ankiImport,
            now: widget.now,
            random: widget.random,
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
            lastLesson: widget.lastLesson,
            now: widget.now,
            random: widget.random,
            openUrl: widget.openUrl,
          ),
        // Montada só na primeira entrada: os dados da escrita são carregados quando o usuário vai lá.
        HomeTab.writing => _entries[tab]! == 0 && _tab != tab
            ? const SizedBox.shrink()
            : WritingPage(
                db: widget.db,
                settings: widget.writing,
                loadKit: widget.loadWriting,
                now: widget.now,
                openUrl: widget.openUrl,
                active: _tab == HomeTab.writing,
              ),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = {
      // Ícones de contorno como nas capturas; Kana usa o próprio あ.
      HomeTab.home: (l.navHome, const Icon(Icons.home_outlined), const Icon(Icons.home_outlined)),
      HomeTab.decks: (l.navDecks, const Icon(Icons.filter_none_outlined), const Icon(Icons.filter_none_outlined)),
      HomeTab.kana: (l.kanaTitle, const KanaGlyphIcon(), const KanaGlyphIcon()),
      HomeTab.lessons: (l.lessonsTitle, const OpenBookIcon(), const OpenBookIcon()),
      HomeTab.writing: (l.writingTitle, const Icon(Icons.draw_outlined), const Icon(Icons.draw_outlined)),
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
                    // Largura e linha da barra lateral como na captura do desktop.
                    minWidth: 96,
                    leading: const SizedBox(height: 28),
                    destinations: [
                      for (final (label, icon, selected) in labels.values)
                        NavigationRailDestination(
                          icon: icon,
                          selectedIcon: selected,
                          label: Text(label),
                          padding: const EdgeInsets.symmetric(vertical: 8),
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
                  // A linha e a altura da barra inferior como na captura do celular.
                  const Divider(height: 1),
                  NavigationBar(
                    height: 72,
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) => selectTab(HomeTab.values[i]),
                    destinations: [
                      for (final (label, icon, selected) in labels.values)
                        NavigationDestination(icon: icon, selectedIcon: selected, label: label),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

/// O あ da aba Kana, no tamanho e na cor dos ícones da barra.
class KanaGlyphIcon extends StatelessWidget {
  const KanaGlyphIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = icon.size ?? 24;
    return SizedBox.square(
      dimension: size,
      // RichText e não Text: os rótulos das abas continuam sendo os únicos Text da barra.
      child: Center(
        child: RichText(text: TextSpan(text: 'あ', style: TextStyle(fontSize: size * 0.8, height: 1, color: icon.color))),
      ),
    );
  }
}

/// O livro aberto de contorno de Lições, como nas capturas; o Material não tem
/// um livro aberto só de traço.
class OpenBookIcon extends StatelessWidget {
  const OpenBookIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = icon.size ?? 24;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _OpenBookPainter(icon.color ?? const Color(0xFF000000))),
    );
  }
}

class _OpenBookPainter extends CustomPainter {
  _OpenBookPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Desenho numa grade de 24: duas páginas que se encontram na lombada.
    final s = size.width / 24;
    canvas.scale(s);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final left = Path()
      ..moveTo(12, 7.5)
      ..cubicTo(10.5, 5.6, 7, 4.8, 2.5, 5)
      ..lineTo(2.5, 18)
      ..cubicTo(7, 17.8, 10.5, 18.6, 12, 20)
      ..close();
    final right = Path()
      ..moveTo(12, 7.5)
      ..cubicTo(13.5, 5.6, 17, 4.8, 21.5, 5)
      ..lineTo(21.5, 18)
      ..cubicTo(17, 17.8, 13.5, 18.6, 12, 20)
      ..close();
    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
  }

  @override
  bool shouldRepaint(_OpenBookPainter old) => old.color != color;
}
