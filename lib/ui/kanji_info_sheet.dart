import 'package:flutter/material.dart';

import '../domain/writing/kanji_dictionary.dart';
import '../domain/writing/stroke_library.dart';
import '../domain/writing/writing_history_service.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'hidden_block.dart';
import 'listen_buttons.dart';
import 'settings_page.dart';
import 'stroke_order_page.dart';

/// Abre a ordem dos traços de [char].
typedef StrokeOrderOpener = void Function(BuildContext context, String char, List<Stroke> strokes);

/// Abre a tradução dos caracteres de um candidato, no primeiro kanji (REC-15); sem kanji, no
/// primeiro caractere.
Future<void> showKanjiInfo(
  BuildContext context, {
  required String text,
  required KanjiDictionary kanji,
  required StrokeLibrary strokes,
  required WritingSettings settings,
  StrokeOrderOpener? onStrokeOrder,
}) {
  final chars = [for (final r in text.runes) String.fromCharCode(r)];
  final first = chars.indexWhere((c) => WritingHistoryService.isKanji(c.runes.first));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => KanjiInfoSheet(
      characters: chars,
      initial: first < 0 ? 0 : first,
      kanji: kanji,
      strokes: strokes,
      settings: settings,
      onStrokeOrder: onStrokeOrder,
    ),
  );
}

/// A tradução de um caractere: leituras em kana e romaji e o significado, cada um num bloco que
/// "Esconder traduções" cobre (INFO-01 a INFO-07, HIDE-01 a HIDE-06), ouvir e ordem dos traços.
class KanjiInfoSheet extends StatefulWidget {
  const KanjiInfoSheet({
    super.key,
    required this.characters,
    this.initial = 0,
    required this.kanji,
    required this.strokes,
    required this.settings,
    this.onStrokeOrder,
  });

  /// Os caracteres do candidato; com mais de um, ficam tocáveis no topo (REC-15).
  final List<String> characters;
  final int initial;
  final KanjiDictionary kanji;
  final StrokeLibrary strokes;
  final WritingSettings settings;
  final StrokeOrderOpener? onStrokeOrder;

  @override
  State<KanjiInfoSheet> createState() => _KanjiInfoSheetState();
}

class _KanjiInfoSheetState extends State<KanjiInfoSheet> {
  late int _index = widget.initial;

  @override
  Widget build(BuildContext context) {
    final char = widget.characters[_index];
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.characters.length > 1)
                Wrap(
                  key: const ValueKey('info-characters'),
                  spacing: 8,
                  children: [
                    for (final (i, c) in widget.characters.indexed)
                      ChoiceChip(
                        label: Text(c, style: kanjiSerif().copyWith(fontSize: 20)),
                        selected: i == _index,
                        onSelected: (_) => setState(() => _index = i),
                      ),
                  ],
                ),
              // A chave por caractere faz os blocos voltarem cobertos em outro caractere (HIDE-03).
              _CharacterInfo(
                key: ValueKey('info-$char'),
                char: char,
                info: widget.kanji.lookup(char),
                strokes: widget.strokes.strokesOf(char),
                hide: widget.settings.hideTranslations,
                onStrokeOrder: widget.onStrokeOrder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CharacterInfo extends StatelessWidget {
  const _CharacterInfo({
    super.key,
    required this.char,
    required this.info,
    required this.strokes,
    required this.hide,
    required this.onStrokeOrder,
  });

  final String char;
  final KanjiInfo? info;
  final List<Stroke>? strokes;
  final bool hide;
  final StrokeOrderOpener? onStrokeOrder;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final info = this.info;
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(text, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        );
    Widget lines(List<String> texts) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final t in texts) if (t.isNotEmpty) Text(t, style: theme.textTheme.titleMedium)],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(char, key: const ValueKey('info-character'), style: kanjiSerif().copyWith(fontSize: 64)),
            const SizedBox(width: 16),
            if (info != null) ListenButtons(text: info.firstReading, showSlow: false),
          ],
        ),
        // INFO-07: fora do conjunto do app, só o aviso, sem a ordem dos traços.
        if (info == null)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.writingNoData))
        else if (info.isKana) ...[
          label(l.writingRomaji),
          HiddenBlock(hidden: hide, child: lines([info.romaji])),
        ] else ...[
          label(l.writingReadings),
          HiddenBlock(hidden: hide, child: lines([info.onKana.join('、'), info.kunKana.join('、')])),
          label(l.writingRomaji),
          HiddenBlock(hidden: hide, child: lines([info.onRomaji.join(', '), info.kunRomaji.join(', ')])),
          // INFO-03: sem português no KANJIDIC2, o inglês dele.
          label(info.meaningPt.isEmpty ? l.writingMeaningEnglish : l.writingMeaning),
          HiddenBlock(hidden: hide, child: lines([info.meaningPt.isEmpty ? info.meaningEn : info.meaningPt])),
        ],
        // ORD-01: só caracteres do conjunto têm os traços (INFO-07).
        if (info != null && strokes != null)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: OutlinedButton.icon(
              onPressed: () => (onStrokeOrder ?? openStrokeOrder)(context, char, strokes!),
              icon: const Icon(Icons.gesture),
              label: Text(l.writingStrokeOrder),
            ),
          ),
      ],
    );
  }
}
