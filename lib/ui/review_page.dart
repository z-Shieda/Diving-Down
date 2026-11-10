import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/review_service.dart';
import '../domain/review_session.dart';
import '../l10n/app_localizations.dart';

/// Sessão de revisão: frente, verso, as quatro respostas e o placar no fim
/// (ANS-01 a ANS-05, REV-07). A fila é da [ReviewSession]; cada resposta é gravada
/// pela [ReviewService] no momento do toque.
class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.db,
    required this.session,
    this.practice = false,
    this.now = DateTime.now,
  });

  final AppDatabase db;
  final ReviewSession session;

  /// Treino livre: as respostas são gravadas com a marca de treino (DAY-06).
  final bool practice;
  final DateTime Function() now;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final _reviews = ReviewService(widget.db, now: widget.now);
  bool _revealed = false;
  bool _saving = false;

  Future<void> _answer(Grade grade) async {
    final card = widget.session.current!;
    setState(() => _saving = true);
    await _reviews.record(card.id, grade, practice: widget.practice);
    if (!mounted) return;
    setState(() {
      widget.session.answer(grade);
      _revealed = false;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = widget.session;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.review)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: session.finished ? _finished(l, text) : _card(l, text, session.current!),
        ),
      ),
    );
  }

  Widget _finished(AppLocalizations l, TextTheme text) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.sessionFinished, style: text.headlineSmall),
          const SizedBox(height: 16),
          Text(l.score(widget.session.correctCount, widget.session.wrongCount),
              style: text.titleLarge),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.done)),
        ],
      );

  Widget _card(AppLocalizations l, TextTheme text, Card card) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(card.front, style: text.displaySmall, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          if (!_revealed)
            FilledButton(
              onPressed: () => setState(() => _revealed = true),
              child: Text(l.showBack),
            )
          else ...[
            if (card.reading != null) Text(card.reading!, style: text.titleMedium),
            Text(card.back, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _saving ? null : () => _answer(Grade.again),
                  child: Text(l.gradeAgain),
                ),
                for (final (grade, label) in [
                  (Grade.hard, l.gradeHard),
                  (Grade.good, l.gradeGood),
                  (Grade.easy, l.gradeEasy),
                ])
                  FilledButton(
                    onPressed: _saving ? null : () => _answer(grade),
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ],
      );
}
