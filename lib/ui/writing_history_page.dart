import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/writing/writing_deck.dart';
import '../domain/writing/writing_history_service.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'data_revision.dart';
import 'kanji_info_sheet.dart';
import 'settings_page.dart';
import 'writing_page.dart';

/// O histórico da escrita: abas Kanji (busca, contagem, "Adicionar ao deck") e Frases
/// (HIST-02 a HIST-06, FRASE-12 a FRASE-14, DECK-04, DECK-05, EDGE-05).
class WritingHistoryPage extends StatefulWidget {
  const WritingHistoryPage({
    super.key,
    required this.db,
    required this.kit,
    required this.settings,
    required this.onLoadSentence,
  });

  final AppDatabase db;
  final WritingKit kit;
  final WritingSettings settings;

  /// FRASE-13: a frase tocada volta para a linha da frase.
  final ValueChanged<String> onLoadSentence;

  @override
  State<WritingHistoryPage> createState() => _WritingHistoryPageState();
}

class _WritingHistoryPageState extends State<WritingHistoryPage> with ReloadOnSync {
  @override
  void reloadData() {
    _loadKanji();
    _history.sentences().then((s) {
      if (mounted) setState(() => _sentences = s);
    });
  }

  late final _history = WritingHistoryService(widget.db, widget.kit.kanji);
  String _query = '';
  List<WrittenKanjiEntry>? _entries;
  bool _hasAny = false;
  List<WrittenSentence>? _sentences;

  @override
  void initState() {
    super.initState();
    _loadKanji();
    _history.sentences().then((s) {
      if (mounted) setState(() => _sentences = s);
    });
  }

  Future<void> _loadKanji() async {
    final query = _query;
    final all = await _history.list();
    final shown = query.trim().isEmpty ? all : await _history.list(query: query);
    if (!mounted || query != _query) return;
    setState(() {
      _hasAny = all.isNotEmpty;
      _entries = shown;
    });
  }

  /// DECK-04: quantos kanji entraram no deck.
  Future<void> _addToDeck() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = await WritingDeck(widget.db, _history).addAllToDeck(missingBack: l.writingNoData);
    messenger.showSnackBar(SnackBar(content: Text(l.writingAddedToDeck(added))));
  }

  String _when(BuildContext context, DateTime at) {
    final m = MaterialLocalizations.of(context);
    return '${m.formatShortDate(at)} ${m.formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.writingHistory),
          bottom: TabBar(tabs: [Tab(text: l.writingHistoryKanji), Tab(text: l.writingHistorySentences)]),
        ),
        body: TabBarView(children: [_kanjiTab(context), _sentencesTab(context)]),
      ),
    );
  }

  Widget _kanjiTab(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entries = _entries;
    if (entries == null) return const Center(child: CircularProgressIndicator());
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('history-search'),
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.writingHistorySearch),
                  onChanged: (text) {
                    _query = text;
                    _loadKanji();
                  },
                ),
              ),
              const SizedBox(width: 12),
              // DECK-05: sem histórico, desativado.
              FilledButton.tonal(onPressed: _hasAny ? _addToDeck : null, child: Text(l.writingAddToDeck)),
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(child: Text(_hasAny ? l.writingHistoryNotFound : l.writingHistoryEmpty))
              // EDGE-05: só as linhas visíveis são montadas.
              : ListView.builder(
                  key: const ValueKey('history-kanji-list'),
                  itemCount: entries.length,
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    return ListTile(
                      key: ValueKey('history-${e.kanji}'),
                      leading: Text(e.kanji, style: kanjiSerif().copyWith(fontSize: 30)),
                      title: Text(e.meaningIsEnglish ? '${e.meaning} ${l.writingEnglishTag}' : e.meaning),
                      subtitle: Text(l.writingHistoryCount(e.count, _when(context, e.lastWrittenAt))),
                      // HIST-04: a tradução dele.
                      onTap: () => showKanjiInfo(
                        context,
                        text: e.kanji,
                        kanji: widget.kit.kanji,
                        strokes: widget.kit.strokes,
                        settings: widget.settings,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _sentencesTab(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sentences = _sentences;
    if (sentences == null) return const Center(child: CircularProgressIndicator());
    if (sentences.isEmpty) return Center(child: Text(l.writingSentencesEmpty));
    return ListView.builder(
      itemCount: sentences.length,
      itemBuilder: (context, i) {
        final s = sentences[i];
        return ListTile(
          key: ValueKey('sentence-${s.id}'),
          title: Text(s.body, style: kanjiSerif().copyWith(fontSize: 20)),
          subtitle: Text(_when(context, s.savedAt)),
          onTap: () {
            widget.onLoadSentence(s.body);
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}
