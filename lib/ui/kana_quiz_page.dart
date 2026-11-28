import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/kana/kana_chart.dart';
import '../domain/kana/kana_quiz.dart';
import '../l10n/app_localizations.dart';
import 'listen_buttons.dart';
import 'studied_scope.dart';

/// Rodada de 10 perguntas do quiz de kana (QUIZ-03, QUIZ-04, QUIZ-06 a QUIZ-09).
/// Cada resposta é gravada na hora; sair no meio não pede confirmação.
class KanaQuizPage extends StatefulWidget {
  const KanaQuizPage({
    super.key,
    required this.db,
    required this.chart,
    required this.rowIds,
    this.now = DateTime.now,
    this.random,
  });

  final AppDatabase db;
  final KanaChart chart;
  final Set<String> rowIds;
  final DateTime Function() now;
  final Random? random;

  @override
  State<KanaQuizPage> createState() => _KanaQuizPageState();
}

class _KanaQuizPageState extends State<KanaQuizPage> {
  late final _random = widget.random ?? Random();
  late final _service = KanaQuizService(widget.db, now: widget.now);
  late List<KanaQuestion> _questions;
  int _index = 0;

  /// A alternativa tocada na pergunta da tela, ou nula antes do toque.
  int? _chosen;

  /// Acerto de cada pergunta respondida, na ordem.
  final List<bool> _results = [];

  /// (kana, romaji) de cada pergunta errada, sem repetir.
  final Set<(String, String)> _mistakes = {};
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  /// QUIZ-03: uma rodada nova com as mesmas linhas.
  void _start() {
    _questions = KanaQuiz.build(widget.chart, widget.rowIds, _random);
    _index = 0;
    _chosen = null;
    _results.clear();
    _mistakes.clear();
    _finished = false;
  }

  KanaQuestion get _question => _questions[_index];

  /// QUIZ-07: grava o acerto ou o erro e marca as alternativas.
  Future<void> _choose(int option) async {
    final q = _question;
    final correct = option == q.correctIndex;
    setState(() {
      _chosen = option;
      _results.add(correct);
      if (!correct) _mistakes.add(_pair(q));
    });
    await _service.record(q.item.kana, correct);
  }

  /// O kana (ou a palavra) e o romaji da resposta certa.
  (String, String) _pair(KanaQuestion q) {
    final answer = q.options[q.correctIndex];
    return q.direction == KanaQuizDirection.kanaToRomaji ? (q.prompt, answer) : (answer, q.prompt);
  }

  void _continue() {
    setState(() {
      if (_index + 1 == _questions.length) {
        _finished = true;
      } else {
        _index++;
        _chosen = null;
      }
    });
    // SYNC-02: fim do quiz de kana.
    if (_finished) StudiedScope.notify(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.kanaQuiz)),
      body: _finished ? _result(l) : _questionView(l),
    );
  }

  Widget _questionView(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    final q = _question;
    final chosen = _chosen;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l.kanaQuizProgress(_index + 1, _questions.length), style: text.labelLarge, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text(q.prompt, key: const ValueKey('kana-quiz-prompt'), style: text.displayMedium, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        for (final (i, option) in q.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _option(i, option, chosen),
          ),
        if (chosen != null) ...[
          const SizedBox(height: 8),
          Text(
            chosen == q.correctIndex ? l.kanaQuizCorrect : l.kanaQuizWrong,
            style: text.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // VOZ-21, VOZ-22: ouvir o kana ou a palavra só depois de responder, até "Continuar".
          Row(
            children: [
              Expanded(child: FilledButton(onPressed: _continue, child: Text(l.kanaQuizContinue))),
              ListenButtons(key: ObjectKey(q), text: _pair(q).$1),
            ],
          ),
        ],
      ],
    );
  }

  /// A certa ganha a marca de certa; a escolhida errada, a de errada.
  Widget _option(int i, String option, int? chosen) {
    final scheme = Theme.of(context).colorScheme;
    final isCorrect = chosen != null && i == _question.correctIndex;
    final isWrongChoice = chosen == i && !isCorrect;
    final color = isCorrect ? Colors.green.shade600 : (isWrongChoice ? scheme.error : null);
    return OutlinedButton(
      key: ValueKey('kana-quiz-option:$option'),
      onPressed: chosen == null ? () => _choose(i) : null,
      style: color == null
          ? null
          : OutlinedButton.styleFrom(side: BorderSide(color: color, width: 2), disabledForegroundColor: color),
      child: Row(
        children: [
          if (isCorrect) const Icon(Icons.check_circle, key: ValueKey('kana-quiz-mark-correct')),
          if (isWrongChoice) const Icon(Icons.cancel, key: ValueKey('kana-quiz-mark-wrong')),
          const SizedBox(width: 8),
          Expanded(child: Text(option, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge)),
          const SizedBox(width: 32),
        ],
      ),
    );
  }

  /// QUIZ-08: acertos, kana errados com o romaji, "Jogar de novo" e "Voltar".
  Widget _result(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l.kanaQuizScore(_results.where((r) => r).length, _questions.length),
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        if (_mistakes.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l.kanaQuizMistakes, style: text.titleMedium),
          for (final (kana, romaji) in _mistakes)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text(kana, style: text.titleLarge),
                  const SizedBox(width: 16),
                  Text(romaji, style: text.titleMedium),
                ],
              ),
            ),
        ],
        const SizedBox(height: 24),
        FilledButton(onPressed: () => setState(_start), child: Text(l.kanaQuizPlayAgain)),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.kanaQuizBack)),
      ],
    );
  }
}
