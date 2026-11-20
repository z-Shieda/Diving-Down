import 'package:flutter/material.dart';

import '../domain/daily_progress.dart';
import '../domain/lobby_summary.dart';
import '../l10n/app_localizations.dart';
import 'home_shell.dart';

/// Seção Hoje do Início: total, barra do dia, linha de decks e "Revisar"
/// (LOBBY-10, LOBBY-15, LOBBY-48, LOBBY-49).
class LobbyToday extends StatefulWidget {
  const LobbyToday({super.key, required this.summary, required this.progress, required this.onReview});

  final LobbySummary summary;
  final DailyProgress progress;
  final VoidCallback onReview;

  @override
  State<LobbyToday> createState() => _LobbyTodayState();
}

class _LobbyTodayState extends State<LobbyToday> {
  int _reviewed = 0;

  @override
  void initState() {
    super.initState();
    _loadReviewed();
  }

  /// Os números mudaram (revisão, deck novo, virada do dia): relê os revisados.
  @override
  void didUpdateWidget(LobbyToday oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summary != widget.summary) _loadReviewed();
  }

  Future<void> _loadReviewed() async {
    final reviewed = await widget.progress.reviewedToday();
    if (mounted && reviewed != _reviewed) setState(() => _reviewed = reviewed);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = widget.summary;
    final total = summary.totalToday;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Em telas estreitas o número encolhe em vez de estourar a linha.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                l.lobbyToday,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    // LOBBY-10: a soma dos "para hoje" dos decks.
                    Text(
                      '$total',
                      key: const ValueKey('lobby-total'),
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Text(l.lobbyCardsWord(total), style: muted),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // LOBBY-49: revisados hoje ÷ (revisados hoje + para hoje).
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            key: const ValueKey('lobby-progress'),
            value: DailyProgress.fraction(_reviewed, total),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 6),
        if (total == 0)
          // LOBBY-15: sem cartões para hoje, sem o botão "Revisar".
          Text(l.nothingToReviewToday, style: muted)
        else
          // LOBBY-48: os decks com cartões para hoje numa linha, cortada com "…".
          Text(
            [for (final d in summary.todayLine) '${d.name} ${summary.dueOf(d)}'].join(' · '),
            key: const ValueKey('lobby-today-line'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted.merge(theme.textTheme.bodySmall),
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: usesSideNavigation ? 8 : 6),
      child: Row(
        children: [
          Expanded(child: info),
          if (total > 0) ...[
            const SizedBox(width: 16),
            FilledButton(
              onPressed: widget.onReview,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: usesSideNavigation ? 18 : 14),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              child: Text(l.review),
            ),
          ],
        ],
      ),
    );
  }
}
