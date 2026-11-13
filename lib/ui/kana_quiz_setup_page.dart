import 'package:flutter/material.dart';

import '../domain/kana/kana_chart.dart';
import '../l10n/app_localizations.dart';
import 'kana_board.dart';

/// Escolha das linhas do quiz (QUIZ-01, QUIZ-02). "Começar" fecha a tela com os
/// ids das linhas marcadas.
class KanaQuizSetupPage extends StatefulWidget {
  const KanaQuizSetupPage({super.key, required this.chart});

  final KanaChart chart;

  @override
  State<KanaQuizSetupPage> createState() => _KanaQuizSetupPageState();
}

class _KanaQuizSetupPageState extends State<KanaQuizSetupPage> {
  final Set<String> _selected = {};

  void _toggleRow(String id) => setState(() => _selected.contains(id) ? _selected.remove(id) : _selected.add(id));

  /// Marca o grupo todo; com o grupo todo marcado, desmarca.
  void _toggleGroup(List<KanaRow> rows) {
    final ids = [for (final r in rows) r.id];
    setState(() => _selected.containsAll(ids) ? _selected.removeAll(ids) : _selected.addAll(ids));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.kanaQuizSetupTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final group in KanaGroup.values) ..._group(l, text, group),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _selected.isEmpty ? null : () => Navigator.of(context).pop(Set.of(_selected)),
            child: Text(l.kanaQuizStart),
          ),
        ),
      ),
    );
  }

  List<Widget> _group(AppLocalizations l, TextTheme text, KanaGroup group) {
    final rows = [for (final r in widget.chart.rows) if (r.group == group) r];
    final marked = rows.where((r) => _selected.contains(r.id)).length;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Text(kanaGroupName(l, group), style: text.titleMedium),
      ),
      CheckboxListTile(
        key: ValueKey('kana-quiz-group:${group.name}'),
        tristate: true,
        value: marked == rows.length ? true : (marked == 0 ? false : null),
        onChanged: (_) => _toggleGroup(rows),
        title: Text(l.kanaQuizSelectGroup),
      ),
      for (final row in rows)
        CheckboxListTile(
          key: ValueKey('kana-quiz-row:${row.id}'),
          contentPadding: const EdgeInsets.only(left: 40, right: 16),
          value: _selected.contains(row.id),
          onChanged: (_) => _toggleRow(row.id),
          title: Text(row.id == KanaChart.extraRowId ? l.kanaGroupExtra : row.label),
        ),
    ];
  }
}
