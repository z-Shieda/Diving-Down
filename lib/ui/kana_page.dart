import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/kana/kana_chart.dart';
import '../domain/kana/kana_progress.dart';
import '../domain/kana/kana_status.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'settings_page.dart';

/// Nome do estado na língua do app.
String kanaStatusName(AppLocalizations l, KanaStatus status) => switch (status) {
      KanaStatus.newKana => l.kanaStatusNew,
      KanaStatus.learning => l.kanaStatusLearning,
      KanaStatus.learned => l.kanaStatusLearned,
    };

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

class _KanaPageState extends State<KanaPage> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: KanaScript.values.length, vsync: this)
    ..addListener(() => setState(() {}));

  /// PROG-05: a tela abre em Somados.
  KanaSource _source = KanaSource.combined;

  /// Progresso de cada alfabeto; nulo até a primeira leitura (BOARD-06).
  Map<KanaScript, KanaProgress>? _progress;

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

  Future<void> _load() async {
    final catalog = await widget.loadCatalog();
    final service = KanaProgressService(widget.db);
    final progress = <KanaScript, KanaProgress>{};
    for (final script in KanaScript.values) {
      final deck = catalog.decks.singleWhere((d) => d.id == script.catalogId);
      progress[script] = await service.load(KanaChart.build(script, deck));
    }
    if (mounted) setState(() => _progress = progress);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final progress = _progress?[KanaScript.values[_tabs.index]];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.kanaTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [Tab(text: l.catalogHiraganaName), Tab(text: l.catalogKatakanaName)],
        ),
      ),
      // Sem TabBarView: só a aba escolhida é desenhada, sem rolagem horizontal (BOARD-05).
      body: progress == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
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
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [for (final item in progress.chart.items) _cell(l, progress, item)],
                ),
              ],
            ),
    );
  }

  Widget _cell(AppLocalizations l, KanaProgress progress, KanaItem item) {
    final status = kanaStatusName(l, progress.statusOf(item.kana, _source));
    return Semantics(
      container: true,
      label: [item.kana, if (item.romaji.isNotEmpty) item.romaji, status].join(', '),
      excludeSemantics: true,
      child: SizedBox(width: 56, height: 48, child: Center(child: Text(item.kana))),
    );
  }
}
