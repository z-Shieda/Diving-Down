import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/kana/kana_chart.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'home_shell.dart';
import 'kana_quiz_page.dart';
import 'kana_quiz_setup_page.dart';

/// Atividades do Início: Lições, Kana, Quiz de kana, Rodada de fala
/// (LOBBY-20 a LOBBY-22), Escrever (NAV-02), Ouvir (OUVIR-19) e Digitar
/// (DIG-21). Duas por linha no celular (2, 2, 2, 1, DIG-23); no Windows todas
/// numa linha, ou 4 e 3 quando numa linha alguma palavra quebraria (DIG-29).
class LobbyActivities extends StatelessWidget {
  const LobbyActivities({
    super.key,
    required this.onLessons,
    required this.onKana,
    required this.onKanaQuiz,
    required this.onSpeak,
    required this.onWriting,
    this.onListen,
    this.onType,
  });

  final VoidCallback onLessons;
  final VoidCallback onKana;
  final VoidCallback onKanaQuiz;

  /// Nulo enquanto os decks carregam.
  final VoidCallback? onSpeak;
  final VoidCallback onWriting;

  /// Nulo enquanto os decks carregam, como [onSpeak].
  final VoidCallback? onListen;

  /// Nulo enquanto os decks carregam, como [onSpeak].
  final VoidCallback? onType;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tiles = [
      _Activity(icon: const OpenBookIcon(), label: l.lessonsTitle, onTap: onLessons),
      _Activity(icon: const _KanaGlyph(), label: l.kanaTitle, onTap: onKana),
      _Activity(icon: const Icon(Icons.help_outline), label: l.lobbyKanaQuiz, onTap: onKanaQuiz),
      _Activity(icon: const Icon(Icons.mic_none), label: l.lobbySpeakingRound, onTap: onSpeak),
      _Activity(icon: const Icon(Icons.draw_outlined), label: l.writingTitle, onTap: onWriting),
      _Activity(icon: const Icon(Icons.headphones_outlined), label: l.lobbyListen, onTap: onListen),
      _Activity(icon: const Icon(Icons.keyboard_outlined), label: l.lobbyType, onTap: onType),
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
    Widget rows(int perRow) => Column(
          children: [
            for (var i = 0; i < tiles.length; i += perRow) ...[
              if (i > 0) const SizedBox(height: 8),
              row(tiles.sublist(i, min(i + perRow, tiles.length))),
            ],
          ],
        );
    return Padding(
      key: const ValueKey('lobby-activities'),
      padding: EdgeInsets.symmetric(vertical: usesSideNavigation ? 8 : 6),
      child: usesSideNavigation
          // DIG-29: numa linha só se a palavra mais longa dos nomes cabe em cada atalho; senão 4 e 3.
          ? LayoutBuilder(builder: (context, constraints) {
              final longest = [for (final tile in tiles) ...tile.label.split(' ')]
                  .map((word) => _labelWidth(context, word))
                  .reduce(max);
              final textWidth = (constraints.maxWidth - 12 * (tiles.length - 1)) / tiles.length - 2 * _tilePadding;
              return longest <= textWidth ? row(tiles) : rows(4);
            })
          : rows(2),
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

/// Respiro interno do atalho no Windows.
const _tilePadding = 18.0;

/// Estilo do nome do atalho no Windows.
TextStyle? _labelStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold);

/// Largura de [text] no estilo do nome do atalho no Windows.
double _labelWidth(BuildContext context, String text) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: _labelStyle(context)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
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
        child: usesSideNavigation
            ? Padding(
                padding: const EdgeInsets.all(_tilePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconTheme.merge(data: IconThemeData(color: scheme.secondary, size: 24), child: icon),
                    const SizedBox(height: 16),
                    Text(label, style: _labelStyle(context)),
                  ],
                ),
              )
            // No celular, ícone e nome numa linha só: as três linhas de atalhos (com Escrever)
            // cabem no lugar das duas de antes (decisão da usuária: "Compactar os atalhos").
            : Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    IconTheme.merge(data: IconThemeData(color: scheme.secondary, size: 20), child: icon),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(label,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis),
                    ),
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
