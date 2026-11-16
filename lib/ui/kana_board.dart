import 'package:flutter/material.dart';

import '../domain/kana/kana_chart.dart';
import '../domain/kana/kana_progress.dart';
import '../domain/kana/kana_status.dart';
import '../domain/speech/speech_text.dart';
import '../l10n/app_localizations.dart';
import 'listen_buttons.dart';

/// Nome do estado na língua do app.
String kanaStatusName(AppLocalizations l, KanaStatus status) => switch (status) {
      KanaStatus.newKana => l.kanaStatusNew,
      KanaStatus.learning => l.kanaStatusLearning,
      KanaStatus.learned => l.kanaStatusLearned,
    };

/// Nome do grupo do quadro na língua do app.
String kanaGroupName(AppLocalizations l, KanaGroup group) => switch (group) {
      KanaGroup.basic => l.kanaGroupBasic,
      KanaGroup.voiced => l.kanaGroupVoiced,
      KanaGroup.combo => l.kanaGroupCombo,
      KanaGroup.extra => l.kanaGroupExtra,
    };

/// BOARD-02: uma cor para cada estado (fundo, texto).
(Color, Color) kanaStatusColors(ColorScheme scheme, KanaStatus status) => switch (status) {
      KanaStatus.newKana => (scheme.surfaceContainerHighest, scheme.onSurface),
      KanaStatus.learning => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      KanaStatus.learned => (scheme.primary, scheme.onPrimary),
    };

/// Quadro de um alfabeto: grupos na ordem, uma linha do quadro por vez (BOARD-01),
/// cada kana com a cor de [source] (BOARD-02) e detalhe ao tocar (BOARD-03, BOARD-04).
class KanaBoard extends StatelessWidget {
  const KanaBoard({super.key, required this.progress, required this.source});

  final KanaProgress progress;
  final KanaSource source;

  static const cellWidth = 56.0;
  static const cellHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final rows = progress.chart.rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in KanaGroup.values) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(kanaGroupName(l, group), style: text.titleMedium),
          ),
          for (final row in rows.where((r) => r.group == group))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [for (final item in row.items) _cell(context, l, item)],
              ),
            ),
        ],
      ],
    );
  }

  Widget _cell(BuildContext context, AppLocalizations l, KanaItem item) {
    final status = progress.statusOf(item.kana, source);
    final (background, foreground) = kanaStatusColors(Theme.of(context).colorScheme, status);
    return Semantics(
      container: true,
      button: true,
      label: [item.kana, if (item.romaji.isNotEmpty) item.romaji, kanaStatusName(l, status)].join(', '),
      excludeSemantics: true,
      child: Material(
        key: ValueKey('kana-cell:${item.kana}'),
        color: background,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showDetail(context, item, status),
          child: SizedBox(
            width: cellWidth,
            height: cellHeight,
            child: Center(
              child: Text(item.kana, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: foreground)),
            ),
          ),
        ),
      ),
    );
  }

  /// BOARD-03: kana, romaji e estado. BOARD-04: o que o sinal faz e as 4 palavras.
  void _showDetail(BuildContext context, KanaItem item, KanaStatus status) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sign = item.sign;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.kana, style: text.displayMedium),
              // VOZ-19, VOZ-20: ouvir o kana; っ, ッ e ー não têm som próprio.
              if (SpeechText.kanaHasSound(item.kana)) ListenButtons(text: item.kana),
              if (sign == null) ...[
                Text(item.romaji, style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(kanaStatusName(l, status), style: text.titleMedium),
              ] else ...[
                Text(
                  switch (sign) {
                    KanaSign.doubleConsonant => l.kanaSignDoubleConsonant,
                    KanaSign.longVowel => l.kanaSignLongVowel,
                  },
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(kanaStatusName(l, status), style: text.bodyMedium),
                const SizedBox(height: 16),
                Text(l.kanaExamples, style: text.labelLarge),
                for (final word in item.words)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(word.kana, style: text.titleLarge),
                        const SizedBox(width: 16),
                        Text(word.romaji, style: text.titleMedium),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
