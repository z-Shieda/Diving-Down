import 'package:flutter/material.dart';

import '../domain/stats/streak.dart';
import '../l10n/app_localizations.dart';

/// Cartão da sequência no Início: "N dias seguidos", "Recorde: M dias" e, sem estudo hoje com
/// sequência, o aviso de manter; o toque abre as estatísticas (SEQ-06, SEQ-07, SEQ-09).
class LobbyStreak extends StatelessWidget {
  const LobbyStreak({super.key, required this.streak, required this.onOpen});

  final Streak streak;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final keep = !streak.studiedToday && streak.current > 0;
    return Card(
      key: const ValueKey('lobby-streak'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_fire_department_outlined, size: 20, color: scheme.primary),
                  const SizedBox(width: 8),
                  // Em telas estreitas os textos encurtam com "…" em vez de estourar a linha.
                  Expanded(
                    child: Text(
                      l.streakDays(streak.current),
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l.streakBest(streak.best),
                      overflow: TextOverflow.ellipsis,
                      style: muted.merge(theme.textTheme.bodySmall),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 18, color: scheme.onSurfaceVariant),
                ],
              ),
              // SEQ-07: hoje ainda não foi estudado e há sequência a manter.
              if (keep)
                Padding(
                  padding: const EdgeInsets.only(left: 28),
                  child: Text(l.streakKeep, style: muted.merge(theme.textTheme.bodySmall)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
