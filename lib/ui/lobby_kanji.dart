import 'package:flutter/material.dart';

import '../domain/catalog/catalog.dart';
import '../domain/kanji_of_day.dart';
import '../domain/lessons/romaji.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'catalog_page.dart';
import 'listen_buttons.dart';

/// Cartão "Kanji do dia": kanji, significado, leituras on e kun, exemplo com
/// tradução e o ouvir do exemplo (LOBBY-36 a LOBBY-39, LOBBY-42), com os
/// rótulos e o romaji (LOBBY-52); tocar abre a ficha do kanji (LOBBY-53). Sem
/// o catálogo, o cartão não aparece.
class LobbyKanji extends StatefulWidget {
  const LobbyKanji({super.key, required this.loadCatalog, required this.now, this.wide = false, this.onOpen});

  final CatalogLoader loadCatalog;
  final DateTime Function() now;

  /// LOBBY-53: abre a ficha do kanji tocado.
  final void Function(BuildContext context, String kanji)? onOpen;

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
        return _KanjiCard(entry: KanjiOfDay.pick(deck.kanji, widget.now()), wide: widget.wide, onOpen: widget.onOpen);
      },
    );
  }
}

class _KanjiCard extends StatelessWidget {
  const _KanjiCard({required this.entry, required this.wide, required this.onOpen});

  final KanjiEntry entry;
  final bool wide;
  final void Function(BuildContext context, String kanji)? onOpen;

  /// LOBBY-52: até 3 leituras, cada uma seguida do romaji ("ニチ (nichi)・ジツ (jitsu)"), com "…"
  /// quando há mais; a ficha do kanji mostra todas.
  static String withRomaji(List<String> readings) =>
      [for (final r in readings.take(3)) '$r (${Romaji.fromKana(r)})'].join('・') + (readings.length > 3 ? '…' : '');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final example = entry.example;

    final align = wide ? TextAlign.center : TextAlign.start;
    Widget reading(String label, List<String> values) => Text.rich(
      TextSpan(
        text: '$label ',
        style: muted,
        children: [TextSpan(text: withRomaji(values))],
      ),
      style: text.bodyMedium,
      textAlign: align,
    );
    // LOBBY-52: os rótulos que explicam cada parte do cartão.
    Widget label(String value) => Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        value,
        style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant, letterSpacing: 0.4),
        textAlign: align,
      ),
    );
    final readings = [
      label(l.lobbyKanjiReading),
      if (entry.on.isNotEmpty) reading('on', entry.on),
      if (entry.kun.isNotEmpty) ...[const SizedBox(height: 2), reading('kun', entry.kun)],
    ];

    final header = Row(
      children: [
        Expanded(
          child: Text(
            l.lobbyKanjiOfDay.toUpperCase(),
            style: text.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.bold, letterSpacing: 1.2),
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
      textAlign: align,
    );
    final romaji = Romaji.fromKana(example.kana);
    final exampleLine = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: example.writing),
          // LOBBY-52: a leitura da palavra em kana e em romaji.
          TextSpan(text: example.kana != example.writing ? ' (${example.kana}, $romaji)' : ' ($romaji)', style: muted),
          TextSpan(text: ' · ', style: muted),
          TextSpan(
            text: example.translation,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      key: const ValueKey('lobby-kanji-example'),
      style: text.bodyLarge,
      textAlign: align,
    );

    final open = onOpen;
    return Card(
      key: const ValueKey('lobby-kanji'),
      margin: EdgeInsets.symmetric(vertical: wide ? 8 : 4),
      clipBehavior: Clip.antiAlias,
      // LOBBY-53: tocar no cartão abre a ficha do kanji da aba Escrever.
      child: InkWell(
        onTap: open == null ? null : () => open(context, entry.kanji),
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
                label(l.lobbyKanjiMeaning),
                meaning,
                const SizedBox(height: 12),
                ...readings,
              ] else ...[
                // No celular o significado fica ao lado do kanji e as leituras, mais longas com o
                // romaji, embaixo na largura toda.
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      kanji,
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [label(l.lobbyKanjiMeaning), meaning],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: readings),
                ),
              ],
              // O rótulo do exemplo fica na linha divisória.
              Padding(
                padding: EdgeInsets.only(right: 8, top: wide ? 16 : 6, bottom: wide ? 8 : 2),
                child: Row(
                  children: [
                    label(l.lobbyKanjiExample),
                    const SizedBox(width: 8),
                    Expanded(child: Divider(height: 1, color: scheme.outlineVariant)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Expanded(child: exampleLine),
                    // O cartão abre a ficha do kanji (LOBBY-53).
                    if (onOpen != null) Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
