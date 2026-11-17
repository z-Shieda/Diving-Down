import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/lessons/romaji.dart';
import '../domain/speech/hearer.dart';
import '../domain/speech/speaking_round.dart';
import '../l10n/app_localizations.dart';
import 'hearer_scope.dart';
import 'settings_page.dart';

/// Rodada de fala de um deck: uma palavra por vez, o microfone e o resultado.
class SpeakingPage extends StatefulWidget {
  const SpeakingPage({
    super.key,
    required this.deck,
    required this.round,
    required this.reading,
    this.kanji = const {},
  });

  final Deck deck;
  final SpeakingRound round;
  final ReadingSettings reading;

  /// Kanji do catálogo pelo caractere, para o texto dos botões de ouvir.
  final Map<String, KanjiEntry> kanji;

  @override
  State<SpeakingPage> createState() => _SpeakingPageState();
}

class _SpeakingPageState extends State<SpeakingPage> {
  late Hearer _hearer;

  /// FALA-07: entre o toque no microfone e o fim do reconhecimento.
  bool _listening = false;

  /// READ-03: a leitura escondida aparece depois de tocar.
  bool _readingRevealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hearer = HearerScope.of(context);
  }

  Future<void> _hear() async {
    setState(() => _listening = true);
    await _hearer.hear();
    if (!mounted) return;
    setState(() => _listening = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final round = widget.round;
    final card = round.current;
    return Scaffold(
      appBar: AppBar(title: Text(l.speak)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.speakWordCounter(round.index + 1, round.cards.length),
              style: text.labelLarge, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          // FALA-06: frente e leitura, sem o verso.
          Text(card.front, style: text.displayMedium, textAlign: TextAlign.center),
          if (card.reading case final reading?) _reading(l, text, reading),
          const SizedBox(height: 32),
          Center(
            child: IconButton.filled(
              key: const Key('speak-mic'),
              iconSize: 40,
              icon: const Icon(Icons.mic),
              tooltip: l.speakMicrophone,
              onPressed: _listening ? null : _hear,
            ),
          ),
          if (_listening) Text(l.speakListening, style: text.titleMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  /// READ-06: leitura só em kana ganha o romaji; "Mostrar kana" e "Mostrar romaji"
  /// escondem, e tocar revela. Leitura com outras letras aparece como está.
  Widget _reading(AppLocalizations l, TextTheme text, String reading) {
    if (!Romaji.isKana(reading)) {
      return Text(reading, style: text.titleLarge, textAlign: TextAlign.center);
    }
    return ListenableBuilder(
      listenable: widget.reading,
      builder: (context, _) {
        final showKana = widget.reading.showKana || _readingRevealed;
        final showRomaji = widget.reading.romajiVisible || _readingRevealed;
        final hidden = !showKana || !showRomaji;
        return InkWell(
          key: const ValueKey('speak-reading'),
          onTap: hidden ? () => setState(() => _readingRevealed = true) : null,
          child: Column(
            children: [
              if (showKana) Text(reading, style: text.titleLarge, textAlign: TextAlign.center),
              if (showRomaji)
                Text(Romaji.fromKana(reading), style: text.titleMedium, textAlign: TextAlign.center),
              if (hidden) Text(l.lessonTapToReveal, style: text.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }
}
