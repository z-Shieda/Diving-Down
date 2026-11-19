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
import 'decks_page.dart';
import 'home_shell.dart';
import 'lessons_page.dart';
import 'lobby_activities.dart';
import 'lobby_continue.dart';
import 'lobby_kanji.dart';
import 'lobby_decks.dart';
import 'lobby_review.dart';
import 'lobby_today.dart';
import 'settings_page.dart';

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

  /// LOBBY-27: o Catálogo; ao voltar, o Início mostra os decks adicionados.
  Future<void> _openCatalog() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CatalogPage(db: widget.db, loadCatalog: widget.loadCatalog, now: widget.now),
    ));
    await _controller.load();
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
                  : const TextStyle(fontWeight: FontWeight.bold),
            ),
            toolbarHeight: usesSideNavigation ? 88 : null,
            titleSpacing: usesSideNavigation ? 40 : null,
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
          body: ListView(
            padding: EdgeInsets.symmetric(horizontal: usesSideNavigation ? 40 : 20, vertical: 8),
            children: [
              // LOBBY-36, LOBBY-30: o kanji do dia, com ou sem decks.
              LobbyKanji(loadCatalog: widget.loadCatalog, now: widget.now, wide: usesSideNavigation),
              // LOBBY-40: carregando, o indicador fica no lugar de Hoje e Meus decks.
              if (decks == null || summary == null)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              // LOBBY-26: sem decks, as boas-vindas.
              else if (decks.isEmpty)
                _Welcome(
                  onCatalog: _openCatalog,
                  onImport: _readingApkg ? null : _import,
                  onCreate: () => createDeck(context, _controller),
                )
              else
                LobbyToday(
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
                ),
              // LOBBY-20, LOBBY-30: as atividades aparecem também sem decks.
              LobbyActivities(
                onLessons: () => widget.onSelectTab(HomeTab.lessons),
                onKana: () => widget.onSelectTab(HomeTab.kana),
                onKanaQuiz: () => openKanaQuiz(
                  context,
                  db: widget.db,
                  loadCatalog: widget.loadCatalog,
                  now: widget.now,
                  random: widget.random,
                ),
                onSpeak: decks == null
                    ? null
                    : () => pickJapaneseDeckAndSpeak(
                          context,
                          decks,
                          db: widget.db,
                          reading: widget.reading,
                          loadCatalog: widget.loadCatalog,
                          random: widget.random,
                        ),
              ),
              // LOBBY-32 a LOBBY-34: a última lição aberta e não concluída.
              LobbyContinue(
                db: widget.db,
                reading: widget.reading,
                lastLesson: widget.lastLesson,
                refresh: _controller,
                loadPack: widget.loadLessonPack,
                now: widget.now,
                random: widget.random,
              ),
              if (summary != null && summary.topDecks.isNotEmpty) ...[
                const SizedBox(height: 16),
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
            ],
          ),
        );
      },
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
