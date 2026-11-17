import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/lessons/romaji.dart';
import '../domain/speech/hearer.dart';
import '../domain/speech/speaking_round.dart';
import '../l10n/app_localizations.dart';
import 'hearer_scope.dart';
import 'listen_buttons.dart';
import 'review_page.dart';
import 'settings_page.dart';

/// FALA-11: cor da % por faixa; tons que se leem no tema claro e no escuro.
const speakGreen = Color(0xFF388E3C);
const speakAmber = Color(0xFFB26A00);
const speakRed = Color(0xFFE53935);

Color speakPercentColor(int percent) => percent >= 80
    ? speakGreen
    : percent >= 50
        ? speakAmber
        : speakRed;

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

  /// FALA-08: a % e o texto da última tentativa desta palavra.
  int? _percent;
  String? _heard;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hearer = HearerScope.of(context);
  }

  Future<void> _hear() async {
    setState(() => _listening = true);
    final result = await _hearer.hear();
    if (!mounted) return;
    setState(() {
      _listening = false;
      if (result case Heard(:final alternatives) when alternatives.isNotEmpty) {
        _percent = widget.round.recordAttempt(alternatives);
        _heard = alternatives.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final round = widget.round;
    final card = round.current;
    final percent = _percent, heard = _heard, best = round.best;
    final speech = cardSpeech(widget.deck, card, widget.kanji);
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
          // FALA-08: a % da tentativa, o que foi ouvido e os botões de ouvir.
          if (percent != null && heard != null) ...[
            const SizedBox(height: 24),
            Text('$percent%',
                key: const Key('speak-percent'),
                style: text.displaySmall?.copyWith(color: speakPercentColor(percent)),
                textAlign: TextAlign.center),
            Text(l.speakHeard, style: text.bodyMedium, textAlign: TextAlign.center),
            Text(heard,
                key: const Key('speak-heard'), style: text.titleLarge, textAlign: TextAlign.center),
            if (speech != null) Center(child: ListenButtons(key: ValueKey(card.id), text: speech)),
          ],
          // FALA-14: vale a melhor tentativa da palavra.
          if (best != null)
            Text(l.speakBest(best),
                key: const Key('speak-best'), style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          Center(
            child: IconButton.filled(
              key: const Key('speak-mic'),
              iconSize: 40,
              icon: const Icon(Icons.mic),
              tooltip: l.speakMicrophone,
              // FALA-13: sem microfone depois da terceira tentativa.
              onPressed: _listening || !round.canTry ? null : _hear,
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
