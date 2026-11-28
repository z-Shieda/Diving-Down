import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/kana/kana_chart.dart';
import '../domain/kana/kana_progress.dart';
import '../domain/kana/kana_status.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'data_revision.dart';
import 'kana_board.dart';
import 'kana_deck_banner.dart';
import 'kana_progress_bar.dart';
import 'kana_quiz_page.dart';
import 'kana_quiz_setup_page.dart';
import 'settings_page.dart';

/// Tela de kana: abas Hiragana/Katakana e fonte do progresso (NAV-01, PROG-03, PROG-05).
class KanaPage extends StatefulWidget {
  const KanaPage({
    super.key,
    required this.db,
    required this.reading,
    this.loadCatalog = loadBundledCatalog,
    this.now = DateTime.now,
    this.random,
  });

  final AppDatabase db;
  final ReadingSettings reading;
  final CatalogLoader loadCatalog;
  final DateTime Function() now;
  final Random? random;

  @override
  State<KanaPage> createState() => _KanaPageState();
}

class _KanaPageState extends State<KanaPage> with SingleTickerProviderStateMixin, ReloadOnSync {
  @override
  void reloadData() => _load();

  late final _tabs = TabController(length: KanaScript.values.length, vsync: this)..addListener(() => setState(() {}));

  /// PROG-05: a tela abre em Somados.
  KanaSource _source = KanaSource.combined;

  /// Progresso de cada alfabeto; nulo até a primeira leitura (BOARD-06).
  Map<KanaScript, KanaProgress>? _progress;
  late Catalog _catalog;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// QUIZ-01: a escolha do alfabeto da aba e, com linhas marcadas, a rodada.
  /// PROG-06: ao voltar, relê o progresso.
  Future<void> _openQuiz(KanaProgress progress) async {
    final navigator = Navigator.of(context);
    final rowIds = await navigator.push<Set<String>>(
      MaterialPageRoute(builder: (_) => KanaQuizSetupPage(chart: progress.chart)),
    );
    if (rowIds == null || !mounted) return;
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => KanaQuizPage(
        db: widget.db,
        chart: progress.chart,
        rowIds: rowIds,
        now: widget.now,
        random: widget.random,
      ),
    ));
    await _load();
  }

  Future<void> _load() async {
    final catalog = await widget.loadCatalog();
    final service = KanaProgressService(widget.db);
    final progress = <KanaScript, KanaProgress>{};
    for (final script in KanaScript.values) {
      final deck = catalog.decks.singleWhere((d) => d.id == script.catalogId);
      progress[script] = await service.load(KanaChart.build(script, deck));
    }
    if (mounted) {
      setState(() {
        _catalog = catalog;
        _progress = progress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final script = KanaScript.values[_tabs.index];
    final progress = _progress?[script];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.kanaTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l.catalogHiraganaName),
            Tab(text: l.catalogKatakanaName),
          ],
        ),
      ),
      // Sem TabBarView: só a aba escolhida é desenhada, sem rolagem horizontal (BOARD-05).
      body: progress == null
          ? const Center(child: CircularProgressIndicator())
          // Tudo construído de uma vez: o quadro inteiro tem ~230 células.
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KanaDeckBanner(
                    key: ValueKey(script),
                    db: widget.db,
                    catalogDeck: _catalog.decks.singleWhere((d) => d.id == script.catalogId),
                    deck: progress.deck,
                    reading: widget.reading,
                    onChanged: _load,
                    now: widget.now,
                    random: widget.random,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.quiz),
                      label: Text(l.kanaQuiz),
                      onPressed: () => _openQuiz(progress),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<KanaSource>(
                    segments: [
                      ButtonSegment(value: KanaSource.combined, label: Text(l.kanaSourceCombined)),
                      ButtonSegment(value: KanaSource.review, label: Text(l.kanaSourceReview)),
                      ButtonSegment(value: KanaSource.quiz, label: Text(l.kanaQuiz)),
                    ],
                    selected: {_source},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() => _source = s.single),
                  ),
                  const SizedBox(height: 16),
                  KanaProgressBars(progress: progress, source: _source),
                  KanaBoard(progress: progress, source: _source),
                ],
              ),
            ),
    );
  }
}
