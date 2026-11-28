import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Card;

import '../data/database.dart' hide StudyDays;
import '../domain/catalog/catalog.dart';
import '../domain/lessons/romaji.dart';
import '../domain/stats/study_days.dart';
import '../domain/speech/hearer.dart';
import '../domain/speech/speaking_round.dart';
import '../l10n/app_localizations.dart';
import 'hearer_scope.dart';
import 'listen_buttons.dart';
import 'platform_kind.dart';
import 'review_page.dart';
import 'settings_page.dart';
import 'studied_scope.dart';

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
    required this.studyDays,
    this.kanji = const {},
    this.platform,
  });

  final Deck deck;
  final SpeakingRound round;
  final ReadingSettings reading;

  /// Grava o dia estudado ao ouvir uma palavra (SEQ-02); a % não é gravada.
  final StudyDays studyDays;

  /// Kanji do catálogo pelo caractere, para o texto dos botões de ouvir.
  final Map<String, KanjiEntry> kanji;

  /// Sistema cujos passos os avisos mostram; padrão `defaultTargetPlatform`.
  final TargetPlatform? platform;

  @override
  State<SpeakingPage> createState() => _SpeakingPageState();
}

class _SpeakingPageState extends State<SpeakingPage> {
  /// A gravação da última resposta; o pedido do fim da rodada espera por ela (SYNC-02).
  Future<void> _saved = Future.value();
  late Hearer _hearer;

  /// FALA-07: entre o toque no microfone e o fim do reconhecimento.
  bool _listening = false;

  /// READ-03: a leitura escondida aparece depois de tocar.
  bool _readingRevealed = false;

  /// FALA-08: a % e o texto da última tentativa desta palavra.
  int? _percent;
  String? _heard;

  /// FALA-20, FALA-24: por que a última escuta não trouxe texto.
  HearFailureKind? _failure;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hearer = HearerScope.of(context);
  }

  Future<void> _hear() async {
    setState(() {
      _listening = true;
      _failure = null;
    });
    final result = await _hearer.hear();
    if (!mounted) return;
    setState(() {
      _listening = false;
      switch (result) {
        case Heard(:final alternatives) when alternatives.isNotEmpty:
          _percent = widget.round.recordAttempt(alternatives);
          _heard = alternatives.first;
        case Heard():
          _failure = HearFailureKind.noSpeech;
        // FALA-20 a 24: nenhuma falha gasta tentativa.
        case HearFailure(:final kind):
          _failure = kind;
      }
    });
    // SEQ-02: palavra ouvida conta o dia; a % fica só na tela.
    if (result case Heard(:final alternatives) when alternatives.isNotEmpty) {
      await (_saved = widget.studyDays.markToday());
      if (!mounted) return;
    }
    final l = AppLocalizations.of(context);
    final platform = widget.platform ?? defaultTargetPlatform;
    switch (_failure) {
      case HearFailureKind.permissionDenied:
        await _warn(l.speakMicTitle, micSteps(l, platform));
      case HearFailureKind.unavailable:
        await _warn(l.speakUnavailableTitle, recognizerSteps(l, platform));
      default:
    }
  }

  /// FALA-21, FALA-22: aviso com os passos do sistema; a rodada continua aberta.
  Future<void> _warn(String title, String steps) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(steps),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      );

  /// FALA-15: a palavra seguinte, com ou sem tentativa; depois da última, o resultado.
  void _next() {
    setState(() {
      widget.round.next();
      _percent = null;
      _heard = null;
      _failure = null;
      _readingRevealed = false;
    });
    // SYNC-02: um pedido de sincronização no fim da rodada.
    if (widget.round.finished) StudiedScope.notifyAfter(context, _saved);
  }

  @override
  void dispose() {
    // FALA-25: sair da rodada para a escuta.
    if (_listening) _hearer.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final round = widget.round;
    if (round.finished) return _result(l, text);
    final card = round.current;
    final percent = _percent, heard = _heard, best = round.best;
    final speech = cardSpeech(widget.deck, card, widget.kanji);
    final failure = switch (_failure) {
      HearFailureKind.noSpeech || HearFailureKind.failed => l.speakNoSpeech,
      HearFailureKind.noInternet => l.speakNoInternet,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.speak)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // FALA-23: o reconhecimento de japonês só existe online.
          if (_hearer.onlineOnly) ...[
            Text(l.speakOnline, style: text.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
          ],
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
          if (failure != null) Text(failure, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 32),
          FilledButton(onPressed: _listening ? null : _next, child: Text(l.speakNext)),
        ],
      ),
    );
  }

  /// FALA-16, FALA-17: cada palavra com a sua %, "—" nas puladas, e a média.
  Widget _result(AppLocalizations l, TextTheme text) {
    final round = widget.round;
    String shown(int? percent) => percent == null ? '—' : '$percent%';
    return Scaffold(
      appBar: AppBar(title: Text(l.speakResult)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final (i, card) in round.cards.indexed)
            ListTile(
              title: Text(card.front, style: text.titleLarge),
              trailing: Text(shown(round.results[i]),
                  style: text.titleMedium?.copyWith(
                      color: round.results[i] == null ? null : speakPercentColor(round.results[i]!))),
            ),
          const Divider(),
          ListTile(
            title: Text(l.speakAverage, style: text.titleLarge),
            trailing: Text(shown(round.average),
                key: const Key('speak-average'), style: text.titleLarge),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.done)),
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
