import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart' hide Card;
import '../data/last_lesson_store.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/daily_progress.dart';
import '../domain/lobby_summary.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'deck_actions.dart';
import 'kanji_info_sheet.dart';
import 'decks_page.dart';
import 'home_shell.dart';
import 'lessons_page.dart';
import 'lobby_activities.dart';
import 'lobby_continue.dart';
import 'lobby_kanji.dart';
import 'lobby_decks.dart';
import 'lobby_review.dart';
import 'lobby_streak.dart';
import 'lobby_today.dart';
import 'settings_page.dart';
import 'stats_page.dart';
import 'writing_page.dart';

/// O Início: cabeçalho, boas-vindas ou revisão de hoje e Meus decks
/// (LOBBY-07, LOBBY-26 a LOBBY-30, LOBBY-40, LOBBY-51).
class LobbyPage extends StatefulWidget {
  const LobbyPage({
    super.key,
    required this.controller,
    required this.db,
    required this.reading,
    required this.onSelectTab,
    required this.onOpenSettings,
    required this.lastLesson,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadCatalog = loadBundledCatalog,
    this.writing,
    this.loadWriting = loadBundledWritingKit,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
  });

  final DecksController controller;
  final AppDatabase db;
  final ReadingSettings reading;
  final void Function(HomeTab tab) onSelectTab;
  final VoidCallback onOpenSettings;
  final LastLessonStore lastLesson;
  final LessonPackLoader loadLessonPack;
  final CatalogLoader loadCatalog;

  /// LOBBY-53: a ficha do kanji do dia usa os dados e o "Esconder traduções" da escrita; sem
  /// [writing], o cartão não abre a ficha.
  final WritingSettings? writing;
  final WritingKitLoader loadWriting;
  final DeckFiles files;
  final ApkgRead readApkg;
  final AnkiImportService? ankiImport;
  final DateTime Function() now;
  final Random? random;

  @override
  State<LobbyPage> createState() => _LobbyPageState();
}

class _LobbyPageState extends State<LobbyPage> {
  DecksController get _controller => widget.controller;

  bool _readingApkg = false;

  late final _progress = DailyProgress(widget.db, now: widget.now);

  /// STAT-15: o deck escolhido nas estatísticas, lembrado enquanto o app está aberto.
  final _statsDeck = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _statsDeck.dispose();
    super.dispose();
  }

  /// SEQ-09: a tela de estatísticas.
  Future<void> _openStats() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => StatsPage(db: widget.db, now: widget.now, deck: _statsDeck),
    ));
    if (mounted) await _controller.load();
  }

  /// SEQ-08: depois de uma atividade aberta do Início, os números e a sequência são relidos.
  Future<void> _reloadAfter(Future<void> activity) async {
    await activity;
    if (mounted) await _controller.load();
  }

  /// LOBBY-27: o Catálogo; ao voltar, o Início mostra os decks adicionados.
  Future<void> _openCatalog() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CatalogPage(db: widget.db, loadCatalog: widget.loadCatalog, now: widget.now),
    ));
    await _controller.load();
  }

  /// OUVIR-17, OUVIR-20: a rodada de ouvir; ao voltar, o Início relê os decks,
  /// e com eles a revisão de hoje, para contar as revisões gravadas.
  Future<void> _listen(List<Deck> decks) async {
    await pickJapaneseDeckAndListen(context, decks, db: widget.db, random: widget.random, now: widget.now);
    if (mounted) await _controller.load();
  }

  /// LOBBY-28: a mesma escolha de arquivo do Importar da aba Decks.
  Future<void> _import() => importDeckFile(
        context,
        controller: _controller,
        db: widget.db,
        files: widget.files,
        loadLessonPack: widget.loadLessonPack,
        readApkg: widget.readApkg,
        ankiImport: widget.ankiImport,
        now: widget.now,
        onReading: (reading) {
          if (mounted) setState(() => _readingApkg = reading);
        },
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final now = widget.now();
        final decks = _controller.decks;
        final summary = decks == null ? null : LobbySummary(decks, _controller.dueToday);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              l.appTitle,
              style: usesSideNavigation
                  ? Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)
                  // Título pequeno no celular, como na captura.
                  : const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            toolbarHeight: usesSideNavigation ? 88 : 48,
            titleSpacing: usesSideNavigation ? 40 : 20,
            bottom: _readingApkg
                ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator())
                : null,
            actions: [
              // LOBBY-51: no Windows, a data por extenso; a engrenagem fica na barra lateral.
              if (usesSideNavigation)
                Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: Text(
                    l.lobbyDate('${now.weekday}', now),
                    key: const ValueKey('lobby-date'),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                )
              else
                // LOBBY-07: a engrenagem abre as Configurações.
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: l.settings,
                  onPressed: widget.onOpenSettings,
                ),
            ],
          ),
          body: _body(context, decks, summary),
        );
      },
    );
  }

  /// A ordem das capturas: no celular uma coluna (kanji, Hoje, atividades,
  /// Continuar, Meus decks); no Windows duas (Hoje, atividades e Meus decks |
  /// kanji grande e Continuar) (LOBBY-44 a LOBBY-47).
  Widget _body(BuildContext context, List<Deck>? decks, LobbySummary? summary) {
    // LOBBY-36, LOBBY-30: o kanji do dia, com ou sem decks.
    final writing = widget.writing;
    // No Windows o kanji grande fica só nas duas colunas; numa janela estreita, o cartão do celular.
    LobbyKanji kanjiCard({required bool wide}) => LobbyKanji(
      loadCatalog: widget.loadCatalog,
      now: widget.now,
      wide: wide,
      // LOBBY-53: a mesma ficha da aba Escrever, com leituras, significado e ordem dos traços.
      onOpen: writing == null
          ? null
          : (context, char) async {
              final kit = await widget.loadWriting();
              if (!context.mounted) return;
              await showKanjiInfo(context, text: char, kanji: kit.kanji, strokes: kit.strokes, settings: writing);
            },
    );
    final kanji = kanjiCard(wide: false);
    final Widget today;
    if (decks == null || summary == null) {
      // LOBBY-40: carregando, o indicador fica no lugar de Hoje e Meus decks.
      today = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (decks.isEmpty) {
      // LOBBY-26: sem decks, as boas-vindas.
      today = _Welcome(
        onCatalog: _openCatalog,
        onImport: _readingApkg ? null : _import,
        onCreate: () => createDeck(context, _controller),
      );
    } else {
      final section = LobbyToday(
        summary: summary,
        progress: _progress,
        onReview: () => reviewChain(
          context,
          controller: _controller,
          db: widget.db,
          reading: widget.reading,
          now: widget.now,
          random: widget.random,
        ),
      );
      // No Windows, Hoje fica num cartão, como na captura do desktop.
      today = usesSideNavigation
          ? Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(padding: const EdgeInsets.fromLTRB(24, 16, 24, 16), child: section),
            )
          : section;
    }
    // LOBBY-20, LOBBY-30: as atividades aparecem também sem decks.
    final activities = LobbyActivities(
      onLessons: () => widget.onSelectTab(HomeTab.lessons),
      onKana: () => widget.onSelectTab(HomeTab.kana),
      onWriting: () => widget.onSelectTab(HomeTab.writing),
      onKanaQuiz: () => _reloadAfter(openKanaQuiz(
        context,
        db: widget.db,
        loadCatalog: widget.loadCatalog,
        now: widget.now,
        random: widget.random,
      )),
      onSpeak: decks == null
          ? null
          : () => _reloadAfter(pickJapaneseDeckAndSpeak(
                context,
                decks,
                db: widget.db,
                reading: widget.reading,
                loadCatalog: widget.loadCatalog,
                random: widget.random,
              )),
      onListen: decks == null ? null : () => _listen(decks),
      // DIG-21: a rodada de digitar; ao voltar, o Início relê os decks.
      onType: decks == null
          ? null
          : () => _reloadAfter(pickJapaneseDeckAndType(
                context,
                decks,
                db: widget.db,
                loadCatalog: widget.loadCatalog,
                random: widget.random,
                now: widget.now,
              )),
    );
    // LOBBY-32 a LOBBY-34: a última lição aberta e não concluída.
    final continueCard = LobbyContinue(
      db: widget.db,
      reading: widget.reading,
      lastLesson: widget.lastLesson,
      refresh: _controller,
      loadPack: widget.loadLessonPack,
      now: widget.now,
      random: widget.random,
      onReturn: _controller.load,
    );
    // SEQ-06, SEQ-08: a sequência, lida com os decks a cada volta ao Início.
    final streak = _controller.streak;
    final streakCard = decks == null || streak == null
        ? const SizedBox.shrink()
        : LobbyStreak(streak: streak, onOpen: _openStats);
    final myDecks = [
      if (summary != null && summary.topDecks.isNotEmpty) ...[
        SizedBox(height: usesSideNavigation ? 8 : 4),
        LobbyDecks(
          summary: summary,
          onOpen: (deck) => openDeck(
            context,
            deck,
            controller: _controller,
            db: widget.db,
            reading: widget.reading,
            now: widget.now,
            random: widget.random,
          ),
          onSeeAll: () => widget.onSelectTab(HomeTab.decks),
        ),
      ],
    ];

    final side = usesSideNavigation ? 40.0 : 20.0;
    final oneColumn = ListView(
      padding: EdgeInsets.fromLTRB(side, 0, side, 16),
      children: [kanji, today, streakCard, activities, continueCard, ...myDecks],
    );
    if (!usesSideNavigation) return oneColumn;
    // Janela estreita no Windows: uma coluna, para Hoje não espremer a linha de decks.
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 960
          ? oneColumn
          : _twoColumns(
              today: today,
              activities: activities,
              myDecks: myDecks,
              kanji: kanjiCard(wide: true),
              continueCard: continueCard,
              streakCard: streakCard,
            ),
    );
  }

  /// As duas colunas da captura do desktop: Hoje, atividades e Meus decks |
  /// kanji e Continuar.
  Widget _twoColumns({
    required Widget today,
    required Widget activities,
    required List<Widget> myDecks,
    required Widget kanji,
    required Widget continueCard,
    required Widget streakCard,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 0, 40, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 638,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [today, const SizedBox(height: 4), activities, ...myDecks],
              ),
            ),
            const SizedBox(width: 25),
            Expanded(
              flex: 440,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [kanji, streakCard, continueCard],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// LOBBY-26: mensagem de boas-vindas com os três caminhos.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onCatalog, required this.onImport, required this.onCreate});

  final VoidCallback onCatalog;
  final VoidCallback? onImport;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('lobby-welcome'),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.lobbyWelcome, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: onCatalog,
                  icon: const Icon(Icons.library_add),
                  label: Text(l.catalogTitle),
                ),
                FilledButton.tonalIcon(
                  onPressed: onImport,
                  icon: const Icon(Icons.file_open),
                  label: Text(l.ankiImportTitle),
                ),
                FilledButton.tonalIcon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add),
                  label: Text(l.createDeck),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
