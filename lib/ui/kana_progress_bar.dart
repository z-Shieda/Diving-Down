import 'package:flutter/material.dart';

import '../domain/kana/kana_chart.dart';
import '../domain/kana/kana_progress.dart';
import '../domain/kana/kana_status.dart';
import '../l10n/app_localizations.dart';
import 'kana_board.dart';

/// Barra geral e uma por grupo, com as contagens de [source] (PROG-01, PROG-02).
/// Na visão Revisão o grupo de extras não tem barra (PROG-04).
class KanaProgressBars extends StatelessWidget {
  const KanaProgressBars({super.key, required this.progress, required this.source});

  final KanaProgress progress;
  final KanaSource source;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KanaProgressBar(title: l.kanaGroupAll, counts: progress.count(source)),
        for (final group in KanaGroup.values)
          if (!(source == KanaSource.review && group == KanaGroup.extra))
            KanaProgressBar(title: kanaGroupName(l, group), counts: progress.count(source, group: group)),
      ],
    );
  }
}

/// Uma barra com dois trechos, Aprendido e Aprendendo, proporcionais ao total.
class KanaProgressBar extends StatelessWidget {
  const KanaProgressBar({super.key, required this.title, required this.counts});

  final String title;
  final KanaCounts counts;

  static const learnedKey = ValueKey('kana-bar-learned');
  static const learningKey = ValueKey('kana-bar-learning');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final total = counts.total == 0 ? 1 : counts.total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleSmall),
          Text(l.kanaProgressCounts(counts.learned, counts.learning, counts.total), style: text.bodySmall),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: LayoutBuilder(
                builder: (context, constraints) => ColoredBox(
                  color: kanaStatusColors(scheme, KanaStatus.newKana).$1,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        key: learnedKey,
                        width: constraints.maxWidth * counts.learned / total,
                        child: ColoredBox(color: kanaStatusColors(scheme, KanaStatus.learned).$1),
                      ),
                      SizedBox(
                        key: learningKey,
                        width: constraints.maxWidth * counts.learning / total,
                        child: ColoredBox(color: kanaStatusColors(scheme, KanaStatus.learning).$1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
