import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Card;

import '../data/database.dart' hide StudyDays;
import '../domain/review_service.dart';
import '../domain/stats/study_days.dart';
import '../domain/typing/typing_round.dart';
import '../l10n/app_localizations.dart';
import 'romaji_kana_formatter.dart';
import 'speaking_page.dart';
import 'studied_scope.dart';

/// Rodada de digitar de um deck: o usuário vê a palavra, digita a leitura
/// (romaji vira kana) e confere; no fim, o resultado.
class TypingPage extends StatefulWidget {
  const TypingPage({
    super.key,
    required this.deck,
    required this.round,
    required this.reviews,
    required this.studyDays,
  });

  final Deck deck;
  final TypingRound round;

  /// Grava a resposta dos cartões na data (DIG-16, DIG-17).
  final ReviewService reviews;

  /// Toda resposta conta o dia estudado (DIG-18).
  final StudyDays studyDays;

  @override
  State<TypingPage> createState() => _TypingPageState();
}

class _TypingPageState extends State<TypingPage> {
  /// A gravação da última resposta; o pedido do fim da rodada espera por ela (SYNC-02).
  Future<void> _saved = Future.value();
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // DIG-12: "Conferir" acompanha o texto do campo.
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _canCheck => widget.round.currentAnswer == null && _controller.text.trim().isNotEmpty;

  /// DIG-07: "Conferir" ou Enter.
  Future<void> _check() async {
    if (!_canCheck) return;
    final card = widget.round.current;
    final answer = widget.round.check(_controller.text);
    if (answer == null) return;
    await _save(card, answer);
  }

  /// DIG-11: "Não sei" conta como errada.
  Future<void> _giveUp() async {
    if (widget.round.currentAnswer != null) return;
    final card = widget.round.current;
    await _save(card, widget.round.giveUp());
  }

  /// DIG-15 a DIG-18: grava na hora o dia estudado e, para cartão na data,
  /// a revisão com a nota; sair depois mantém o que já foi gravado.
  Future<void> _save(Card card, TypingAnswer answer) async {
    setState(() {});
    await (_saved = _record(card, answer.grade));
  }

  Future<void> _record(Card card, Grade? grade) async {
    await widget.studyDays.markToday();
    if (grade != null) await widget.reviews.record(card.id, grade);
  }

  /// DIG-13: a próxima palavra com o campo vazio, ou o resultado.
  void _next() {
    setState(widget.round.next);
    // SYNC-02: um pedido de sincronização no fim da rodada.
    if (widget.round.finished) StudiedScope.notifyAfter(context, _saved);
    _controller.clear();
    if (!widget.round.finished) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final round = widget.round;
    if (round.finished) return _result(l, text);
    final answer = round.currentAnswer;
    final card = round.current;
    final color = answer == null ? null : (answer.correct ? speakGreen : speakRed);
    return Scaffold(
      appBar: AppBar(title: Text(l.typeRound)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // DIG-04: a frente e "Palavra N de T", sem leitura nem significado.
          Text(l.listenWordOf(round.index + 1, round.total),
              key: const Key('type-counter'), style: text.labelLarge, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Text(card.front, key: const Key('type-front'), style: text.displayMedium, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          TextField(
            key: const Key('type-field'),
            controller: _controller,
            focusNode: _focus,
            autofocus: true,
            enabled: answer == null,
            inputFormatters: const [RomajiKanaFormatter()],
            // Sugestões do teclado trocam o texto e quebram a conversão.
            autocorrect: false,
            enableSuggestions: false,
            keyboardType:
                defaultTargetPlatform == TargetPlatform.android ? TextInputType.visiblePassword : TextInputType.text,
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(color: color),
            decoration: InputDecoration(
              hintText: l.typeHint,
              border: const OutlineInputBorder(),
              disabledBorder: color == null
                  ? null
                  : OutlineInputBorder(borderSide: BorderSide(color: color, width: 2)),
            ),
            onSubmitted: (_) => _check(),
          ),
          const SizedBox(height: 16),
          if (answer == null)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton(
                  key: const Key('type-check'),
                  onPressed: _canCheck ? _check : null,
                  child: Text(l.typeCheck),
                ),
                OutlinedButton(key: const Key('type-dont-know'), onPressed: _giveUp, child: Text(l.typeDontKnow)),
              ],
            )
          else ...[
            // DIG-09, DIG-10, DIG-11: a correção.
            if (answer.typed.isNotEmpty)
              Text(l.typeYouTyped(answer.typed),
                  key: const Key('type-typed'),
                  style: text.titleMedium?.copyWith(color: color),
                  textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l.typeReadings(answer.readings.join('、')),
                key: const Key('type-readings'), style: text.titleLarge, textAlign: TextAlign.center),
            Text(l.typeMeaning(card.back),
                key: const Key('type-meaning'), style: text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(key: const Key('type-continue'), onPressed: _next, child: Text(l.exerciseContinue)),
          ],
        ],
      ),
    );
  }

  /// DIG-14: "N de T acertos" e as palavras erradas com as leituras aceitas.
  Widget _result(AppLocalizations l, TextTheme text) {
    final round = widget.round;
    final wrong = round.wrongCards;
    return Scaffold(
      appBar: AppBar(title: Text(l.typeRound)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.listenScore(round.correctCount, round.total),
              key: const Key('type-score'), style: text.headlineMedium, textAlign: TextAlign.center),
          if (wrong.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(l.listenWrongWords, style: text.titleMedium),
            for (final card in wrong)
              ListTile(
                key: ValueKey('type-wrong-${card.id}'),
                title: Text(card.front, style: text.titleLarge),
                subtitle: Text(round.answersFor(card).join('、')),
              ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.done)),
        ],
      ),
    );
  }
}
