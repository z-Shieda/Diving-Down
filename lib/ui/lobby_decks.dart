import 'package:flutter/material.dart';

import '../data/database.dart' hide Card;
import '../domain/lobby_summary.dart';
import '../l10n/app_localizations.dart';
import 'home_shell.dart';

/// Meus decks no Início: até 5 decks com os cartões para hoje, "Ver todos"
/// com mais de 5 no celular e sempre no Windows (LOBBY-17 a LOBBY-19, LOBBY-41,
/// LOBBY-50, LOBBY-54).
class LobbyDecks extends StatelessWidget {
  const LobbyDecks({super.key, required this.summary, required this.onOpen, required this.onSeeAll});

  final LobbySummary summary;
  final void Function(Deck deck) onOpen;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final decks = summary.topDecks;
    return Column(
      key: const ValueKey('lobby-decks'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.decksTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ),
            // LOBBY-54: no Windows, como na captura do desktop, mesmo com 5 decks ou menos.
            if (summary.hasMore || usesSideNavigation)
              TextButton(
                onPressed: onSeeAll,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.secondary,
                  // No celular o botão não cresce a linha do título.
                  visualDensity: usesSideNavigation ? null : VisualDensity.compact,
                  tapTargetSize: usesSideNavigation ? null : MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                child: Text(l.lobbySeeAll),
              ),
          ],
        ),
        const SizedBox(height: 4),
        // No Windows uma lista; no celular, cartões lado a lado.
        if (usesSideNavigation)
          Card.outlined(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, deck) in decks.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  InkWell(
                    onTap: () => onOpen(deck),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(child: Text(deck.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 12),
                          _Due(count: summary.dueOf(deck), emphasize: true),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final deck in decks)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SizedBox(
                      width: 150,
                      child: Card.outlined(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onOpen(deck),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  deck.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                _Due(count: summary.dueOf(deck)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// LOBBY-17: o número para hoje; LOBBY-50: "em dia" quando é 0.
class _Due extends StatelessWidget {
  const _Due({required this.count, this.emphasize = false});

  final int count;

  /// No Windows o número sai em negrito na cor de destaque, como na captura do desktop.
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final text = count == 0 ? l.lobbyUpToDate : l.dueToday(count);
    final at = text.indexOf('$count');
    if (!emphasize || count == 0 || at < 0) return Text(text, style: style);
    final number = TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(text: '$count', style: number),
          TextSpan(text: text.substring(at + '$count'.length)),
        ],
      ),
      style: style,
    );
  }
}
