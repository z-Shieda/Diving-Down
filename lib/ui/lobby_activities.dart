import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/kana/kana_chart.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'home_shell.dart';
import 'kana_quiz_page.dart';
import 'kana_quiz_setup_page.dart';

/// Atividades do Início: Lições, Kana, Quiz de kana e Rodada de fala
/// (LOBBY-20 a LOBBY-22). Duas por linha no celular, as quatro numa linha no
/// Windows.
class LobbyActivities extends StatelessWidget {
  const LobbyActivities({
    super.key,
    required this.onLessons,
    required this.onKana,
    required this.onKanaQuiz,
    required this.onSpeak,
  });

  final VoidCallback onLessons;
  final VoidCallback onKana;
  final VoidCallback onKanaQuiz;

  /// Nulo enquanto os decks carregam.
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tiles = [
      _Activity(icon: const OpenBookIcon(), label: l.lessonsTitle, onTap: onLessons),
      _Activity(icon: const _KanaGlyph(), label: l.kanaTitle, onTap: onKana),
      _Activity(icon: const Icon(Icons.help_outline), label: l.lobbyKanaQuiz, onTap: onKanaQuiz),
      _Activity(icon: const Icon(Icons.mic_none), label: l.lobbySpeakingRound, onTap: onSpeak),
    ];
    Widget row(List<Widget> items) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, tile) in items.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: tile),
              ],
            ],
          ),
        );
    return Padding(
      key: const ValueKey('lobby-activities'),
      padding: EdgeInsets.symmetric(vertical: usesSideNavigation ? 8 : 6),
      child: usesSideNavigation
          ? row(tiles)
          : Column(
              children: [row(tiles.sublist(0, 2)), const SizedBox(height: 10), row(tiles.sublist(2))],
            ),
    );
  }
}

/// O "あ" no lugar do ícone de Kana, como nas capturas.
class _KanaGlyph extends StatelessWidget {
  const _KanaGlyph();

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return SizedBox.square(
      dimension: icon.size,
      child: Center(child: Text('あ', style: TextStyle(fontSize: (icon.size ?? 24) * 0.85, color: icon.color))),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.icon, required this.label, required this.onTap});

  final Widget icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: usesSideNavigation ? const EdgeInsets.all(18) : const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTheme.merge(data: IconThemeData(color: scheme.secondary, size: 24), child: icon),
              SizedBox(height: usesSideNavigation ? 16 : 8),
              Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

/// LOBBY-22: a escolha de linhas do quiz, do hiragana; com linhas marcadas, o quiz.
Future<void> openKanaQuiz(
  BuildContext context, {
  required AppDatabase db,
  required CatalogLoader loadCatalog,
  DateTime Function() now = DateTime.now,
  Random? random,
}) async {
  final navigator = Navigator.of(context);
  final catalog = await loadCatalog();
  const script = KanaScript.hiragana;
  final chart = KanaChart.build(script, catalog.decks.singleWhere((d) => d.id == script.catalogId));
  final rowIds = await navigator.push<Set<String>>(
    MaterialPageRoute(builder: (_) => KanaQuizSetupPage(chart: chart)),
  );
  if (rowIds == null) return;
  await navigator.push(MaterialPageRoute<void>(
    builder: (_) => KanaQuizPage(db: db, chart: chart, rowIds: rowIds, now: now, random: random),
  ));
}
