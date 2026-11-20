import 'package:flutter/material.dart';

import '../domain/catalog/catalog.dart';
import '../domain/kanji_of_day.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'catalog_page.dart';
import 'listen_buttons.dart';

/// Cartão "Kanji do dia": kanji, significado, leituras on e kun, exemplo com
/// tradução e o ouvir do exemplo (LOBBY-36 a LOBBY-39, LOBBY-42). Sem o
/// catálogo, o cartão não aparece.
class LobbyKanji extends StatefulWidget {
  const LobbyKanji({super.key, required this.loadCatalog, required this.now, this.wide = false});

  final CatalogLoader loadCatalog;
  final DateTime Function() now;

  /// No Windows o kanji fica grande e centralizado, como na captura do desktop.
  final bool wide;

  @override
  State<LobbyKanji> createState() => _LobbyKanjiState();
}

class _LobbyKanjiState extends State<LobbyKanji> {
  late final Future<Catalog> _catalog = widget.loadCatalog();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Catalog>(
      future: _catalog,
      builder: (context, snapshot) {
        final deck = snapshot.data?.decks.where((d) => d.id == 'kanji-basicos').firstOrNull;
        if (deck == null || deck.kanji.isEmpty) return const SizedBox.shrink();
        // LOBBY-37: o mesmo kanji o dia todo; a recarga da meia-noite troca.
        return _KanjiCard(entry: KanjiOfDay.pick(deck.kanji, widget.now()), wide: widget.wide);
      },
    );
  }
}

class _KanjiCard extends StatelessWidget {
  const _KanjiCard({required this.entry, required this.wide});

  final KanjiEntry entry;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final example = entry.example;

    Widget reading(String label, List<String> values) => Text.rich(
          TextSpan(text: '$label ', style: muted, children: [TextSpan(text: values.join('・'))]),
          style: text.bodyMedium,
          textAlign: wide ? TextAlign.center : TextAlign.start,
        );

    final header = Row(
      children: [
        Expanded(
          child: Text(
            l.lobbyKanjiOfDay.toUpperCase(),
            style: text.labelMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        // LOBBY-39, LOBBY-42: o ouvir da 009, com o mesmo aviso sem voz.
        ListenButtons(
          text: example.kana,
          showSlow: false,
          style: IconButton.styleFrom(
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
          ),
        ),
      ],
    );
    final kanji = Text(
      entry.kanji,
      key: const ValueKey('lobby-kanji-glyph'),
      style: kanjiSerif().copyWith(fontSize: wide ? 170 : 84, height: 1.0, color: scheme.onSurface),
    );
    final meaning = Text(
      entry.meaning,
      style: (wide ? text.headlineSmall : text.titleLarge)?.copyWith(fontWeight: FontWeight.bold),
      textAlign: wide ? TextAlign.center : TextAlign.start,
    );
    final exampleLine = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: example.writing),
          if (example.kana != example.writing) TextSpan(text: ' (${example.kana})', style: muted),
          TextSpan(text: ' · ', style: muted),
          TextSpan(text: example.translation, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
      key: const ValueKey('lobby-kanji-example'),
      style: text.bodyLarge,
      textAlign: wide ? TextAlign.center : TextAlign.start,
    );

    return Card(
      key: const ValueKey('lobby-kanji'),
      margin: EdgeInsets.symmetric(vertical: wide ? 8 : 4),
      child: Padding(
        padding: wide ? const EdgeInsets.fromLTRB(24, 20, 16, 24) : const EdgeInsets.fromLTRB(20, 8, 8, 12),
        child: Column(
          crossAxisAlignment: wide ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
          children: [
            header,
            if (wide) ...[
              const SizedBox(height: 16),
              Center(child: kanji),
              const SizedBox(height: 16),
              meaning,
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(children: [
                  if (entry.on.isNotEmpty) ...[
                    TextSpan(text: 'on ', style: muted),
                    TextSpan(text: entry.on.join('・')),
                  ],
                  if (entry.on.isNotEmpty && entry.kun.isNotEmpty) TextSpan(text: ' · ', style: muted),
                  if (entry.kun.isNotEmpty) ...[
                    TextSpan(text: 'kun ', style: muted),
                    TextSpan(text: entry.kun.join('・')),
                  ],
                ]),
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    kanji,
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          meaning,
                          const SizedBox(height: 4),
                          if (entry.on.isNotEmpty) reading('on', entry.on),
                          if (entry.kun.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            reading('kun', entry.kun),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Divider(height: wide ? 32 : 16, color: scheme.outlineVariant),
            ),
            Padding(padding: const EdgeInsets.only(right: 8), child: exampleLine),
          ],
        ),
      ),
    );
  }
}
