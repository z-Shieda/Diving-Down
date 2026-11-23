import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/review_service.dart';
import '../domain/speech/listening_round.dart';
import '../domain/speech/speaker.dart';
import '../domain/speech/speech_text.dart';
import '../l10n/app_localizations.dart';
import 'listen_buttons.dart';
import 'speech_scope.dart';

/// Rodada de ouvir de um deck: a voz fala a palavra, o usuário escolhe o
/// significado entre as opções; no fim, o resultado.
class ListeningPage extends StatefulWidget {
  const ListeningPage({
    super.key,
    required this.deck,
    required this.round,
    required this.reviews,
    this.firstSpoken = true,
    this.platform,
  });

  final Deck deck;
  final ListeningRound round;

  /// Grava a resposta dos cartões na data (OUVIR-13, OUVIR-14).
  final ReviewService reviews;

  /// O lançador já falou a 1ª palavra (EDGE-04): a página não repete.
  final bool firstSpoken;

  /// Sistema cujos passos o aviso de voz mostra; padrão `defaultTargetPlatform`.
  final TargetPlatform? platform;

  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> {
  late Speaker _speaker;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speaker = SpeechScope.of(context);
    if (_started) return;
    _started = true;
    // OUVIR-03: a 1ª palavra é falada ao entrar, salvo se o lançador já falou.
    if (!widget.firstSpoken && !widget.round.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _speak(slow: false);
      });
    }
  }

  /// OUVIR-03, OUVIR-05, OUVIR-06: fala a palavra atual; falha da voz mostra o
  /// aviso da 009 e a rodada segue.
  Future<void> _speak({required bool slow}) async {
    final round = widget.round;
    if (round.finished) return;
    final card = round.current;
    final text = SpeechText.forCard(language: widget.deck.language, front: card.front, reading: card.reading);
    if (text == null) return;
    final result = await _speaker.speak(
      text,
      slow: slow,
      owner: this,
      onFailure: () {
        if (mounted) _noVoice();
      },
    );
    if (result == SpeakResult.spoken || !mounted) return;
    await _noVoice();
  }

  Future<void> _noVoice() => showNoVoiceDialog(context, platform: widget.platform);

  @override
  void dispose() {
    // Sair para a fala desta rodada; a 1ª palavra foi pedida pelo lançador
    // em nome da rodada.
    _speaker.stopIfOwner(this);
    _speaker.stopIfOwner(widget.round);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final round = widget.round;
    return Scaffold(
      appBar: AppBar(title: Text(l.listenRound)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // OUVIR-04
          Text(l.listenWordOf(round.index + 1, round.total),
              key: const Key('listen-counter'), style: text.labelLarge, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.tonalIcon(
                key: const Key('listen-again'),
                icon: const Icon(Icons.volume_up),
                label: Text(l.listenAgain),
                onPressed: () => _speak(slow: false),
              ),
              FilledButton.tonalIcon(
                key: const Key('listen-slower'),
                icon: const Icon(Icons.slow_motion_video),
                label: Text(l.listenSlow),
                onPressed: () => _speak(slow: true),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // OUVIR-07: as opções de significado.
          for (final (i, option) in round.options.indexed) ...[
            OutlinedButton(
              key: ValueKey('listen-option-$i'),
              onPressed: () {},
              child: Text(option, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
