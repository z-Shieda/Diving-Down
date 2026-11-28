import 'package:flutter/material.dart' hide Card;

import '../data/database.dart' hide StudyDays;
import '../domain/review_service.dart';
import '../domain/speech/listening_round.dart';
import '../domain/speech/speaker.dart';
import '../domain/speech/speech_text.dart';
import '../domain/stats/study_days.dart';
import '../l10n/app_localizations.dart';
import 'listen_buttons.dart';
import 'speaking_page.dart';
import 'speech_scope.dart';
import 'studied_scope.dart';

/// Rodada de ouvir de um deck: a voz fala a palavra, o usuário escolhe o
/// significado entre as opções; no fim, o resultado.
class ListeningPage extends StatefulWidget {
  const ListeningPage({
    super.key,
    required this.deck,
    required this.round,
    required this.reviews,
    required this.studyDays,
    this.firstSpoken = true,
    this.platform,
  });

  final Deck deck;
  final ListeningRound round;

  /// Grava a resposta dos cartões na data (OUVIR-13, OUVIR-14).
  final ReviewService reviews;

  /// Toda resposta conta o dia estudado, na data ou não (SEQ-03).
  final StudyDays studyDays;

  /// O lançador já falou a 1ª palavra (EDGE-04): a página não repete.
  final bool firstSpoken;

  /// Sistema cujos passos o aviso de voz mostra; padrão `defaultTargetPlatform`.
  final TargetPlatform? platform;

  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> {
  /// A gravação da última resposta; o pedido do fim da rodada espera por ela (SYNC-02).
  Future<void> _saved = Future.value();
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

  /// OUVIR-08 a OUVIR-10, OUVIR-13 a OUVIR-15: marca a resposta e, para
  /// cartão na data, grava a revisão na hora (OUVIR-16). Depois de responder,
  /// outro toque não muda nada.
  Future<void> _answer(String option) async {
    final card = widget.round.current;
    final answer = widget.round.answer(option);
    if (answer == null) return;
    setState(() {});
    await (_saved = _record(card, answer.grade));
  }

  Future<void> _record(Card card, Grade? grade) async {
    await widget.studyDays.markToday();
    if (grade != null) await widget.reviews.record(card.id, grade);
  }

  /// OUVIR-11: a próxima palavra, falada ao aparecer (OUVIR-03).
  void _next() {
    setState(widget.round.next);
    // SYNC-02: um pedido de sincronização no fim da rodada.
    if (widget.round.finished) StudiedScope.notifyAfter(context, _saved);
    _speak(slow: false);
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
    if (round.finished) return _result(l, text);
    final answer = round.currentAnswer;
    final card = round.current;
    return Scaffold(
      appBar: AppBar(title: Text(l.listenRound)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // OUVIR-04
          Text(l.listenWordOf(round.index + 1, round.total),
              key: const Key('listen-counter'), style: text.labelLarge, textAlign: TextAlign.center),
          // OUVIR-08, OUVIR-09: a escrita só aparece depois de responder.
          if (answer != null) ...[
            const SizedBox(height: 24),
            Text(card.front,
                key: const Key('listen-front'), style: text.displayMedium, textAlign: TextAlign.center),
            if (card.reading case final reading? when reading.trim().isNotEmpty)
              Text(reading,
                  key: const Key('listen-reading'), style: text.titleLarge, textAlign: TextAlign.center),
            Text(card.back,
                key: const Key('listen-back'), style: text.titleMedium, textAlign: TextAlign.center),
          ],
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
            _option(i, option, answer),
            const SizedBox(height: 12),
          ],
          if (answer != null) ...[
            const SizedBox(height: 20),
            FilledButton(
                key: const Key('listen-continue'), onPressed: _next, child: Text(l.exerciseContinue)),
          ],
        ],
      ),
    );
  }

  /// OUVIR-12: "N de T acertos" e as palavras erradas com o significado.
  Widget _result(AppLocalizations l, TextTheme text) {
    final round = widget.round;
    final wrong = round.wrongCards;
    return Scaffold(
      appBar: AppBar(title: Text(l.listenRound)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.listenScore(round.correctCount, round.total),
              key: const Key('listen-score'), style: text.headlineMedium, textAlign: TextAlign.center),
          if (wrong.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(l.listenWrongWords, style: text.titleMedium),
            for (final card in wrong)
              ListTile(
                key: ValueKey('listen-wrong-${card.id}'),
                title: Text(card.front, style: text.titleLarge),
                subtitle: Text(card.back),
              ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.done)),
        ],
      ),
    );
  }

  /// OUVIR-08, OUVIR-09: a certa em verde; a escolhida errada em vermelho.
  Widget _option(int i, String option, ListeningAnswer? answer) {
    final color = answer == null
        ? null
        : option == answer.correctOption
            ? speakGreen
            : option == answer.chosen
                ? speakRed
                : null;
    return OutlinedButton(
      key: ValueKey('listen-option-$i'),
      style: color == null
          ? null
          : OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color, width: 2),
            ),
      onPressed: () => _answer(option),
      child: Text(option, textAlign: TextAlign.center),
    );
  }
}
