import 'package:flutter/material.dart';

import '../domain/lessons/exercise_session.dart';
import '../domain/lessons/lesson_completion_service.dart';
import '../domain/lessons/lesson_file.dart';
import '../domain/lessons/romaji.dart';
import '../l10n/app_localizations.dart';
import 'listen_buttons.dart';
import 'settings_page.dart';
import 'studied_scope.dart';

/// Exercício de escolher a tradução e conclusão da lição:
/// EXE-01, EXE-03 a EXE-05, SRS-11, SRS-15.
class ExercisePage extends StatefulWidget {
  const ExercisePage({
    super.key,
    required this.lessonKey,
    required this.lesson,
    required this.session,
    required this.completion,
    required this.reading,
  });

  final String lessonKey;
  final Lesson lesson;
  final ExerciseSession session;
  final LessonCompletionService completion;
  final ReadingSettings reading;

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  /// A pergunta na tela; continua a mesma depois da resposta, até "Continuar".
  late ExerciseQuestion _question = widget.session.current!;

  /// A resposta da pergunta na tela, ou `null` antes do toque.
  ExerciseAnswer? _answer;

  /// Depois da última resposta e de "Continuar": o placar.
  bool _showScore = false;

  /// READ-03: o usuário tocou na palavra para ver a leitura escondida.
  bool _revealed = false;

  Future<void> _choose(String option) async {
    final answer = widget.session.answer(option);
    setState(() => _answer = answer);
    // EXE-05, SRS-11: a última resposta conclui a lição. Antes dela, nada é gravado (SRS-15).
    if (widget.session.finished) {
      await widget.completion.complete(widget.lessonKey, widget.session);
      if (mounted) StudiedScope.notify(context);
    }
  }

  void _continue() {
    setState(() {
      final next = widget.session.current;
      if (next == null) {
        _showScore = true;
      } else {
        _question = next;
        _answer = null;
        _revealed = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.exerciseTitle)),
      body: _showScore ? _score(l) : _questionView(l),
    );
  }

  Widget _score(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.exerciseLessonDone, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(l.exerciseScore(widget.session.correctCount, widget.session.wrongCount),
                style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.exerciseBackToLessons)),
          ],
        ),
      ),
    );
  }

  Widget _questionView(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final word = _question.word;
    final answer = _answer;
    return ListenableBuilder(
      listenable: widget.reading,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.lessonProgress(widget.session.answers.length + (answer == null ? 1 : 0), widget.session.questions.length),
              style: text.labelLarge, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          _wordView(l, word, text),
          const SizedBox(height: 24),
          Text(l.exerciseQuestion, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          for (final option in _question.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _option(option, answer, scheme),
            ),
          if (answer != null) ...[
            const SizedBox(height: 16),
            // VOZ-17, VOZ-18: ouvir só depois de responder, até "Continuar".
            Row(
              children: [
                Expanded(child: FilledButton(onPressed: _continue, child: Text(l.exerciseContinue))),
                ListenButtons(key: ObjectKey(_question), text: word.kana),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// A palavra perguntada; a leitura escondida aparece ao toque (READ-03).
  Widget _wordView(AppLocalizations l, LessonWord word, TextTheme text) {
    final hasKanaLine = word.writing != word.kana;
    final showKana = widget.reading.showKana || _revealed;
    final showRomaji = widget.reading.romajiVisible || _revealed;
    final hidden = (hasKanaLine && !showKana) || !showRomaji;
    return InkWell(
      key: const ValueKey('exercise-word'),
      onTap: hidden ? () => setState(() => _revealed = true) : null,
      child: Column(
        children: [
          Text(word.writing, style: text.displayMedium, textAlign: TextAlign.center),
          if (hasKanaLine && showKana) Text(word.kana, style: text.titleLarge, textAlign: TextAlign.center),
          if (showRomaji) Text(Romaji.fromKana(word.kana), style: text.titleMedium, textAlign: TextAlign.center),
          if (hidden) Text(l.lessonTapToReveal, style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  /// EXE-03: a escolhida certa ganha a marca de certa.
  /// EXE-04: a escolhida errada ganha a marca de errada, e a certa aparece marcada.
  Widget _option(String option, ExerciseAnswer? answer, ColorScheme scheme) {
    final isCorrect = answer != null && option == answer.correctOption;
    final isWrongChoice = answer != null && option == answer.chosen && !answer.correct;
    final color = isCorrect ? Colors.green.shade600 : (isWrongChoice ? scheme.error : null);
    return OutlinedButton(
      key: ValueKey('exercise-option:$option'),
      onPressed: answer == null ? () => _choose(option) : null,
      style: color == null
          ? null
          : OutlinedButton.styleFrom(
              side: BorderSide(color: color, width: 2),
              disabledForegroundColor: color,
            ),
      child: Row(
        children: [
          if (isCorrect) const Icon(Icons.check_circle, key: ValueKey('exercise-mark-correct')),
          if (isWrongChoice) const Icon(Icons.cancel, key: ValueKey('exercise-mark-wrong')),
          const SizedBox(width: 8),
          Expanded(child: Text(option, textAlign: TextAlign.center)),
          const SizedBox(width: 32),
        ],
      ),
    );
  }
}
