import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/review_service.dart';
import '../domain/review_session.dart';
import '../l10n/app_localizations.dart';

/// Sessão de revisão: frente, verso, "acertei"/"errei" e o placar no fim
/// (REV-03 a REV-07). A fila é da [ReviewSession]; cada resposta é gravada
/// pela [ReviewService] no momento do toque.
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.db, required this.session});

  final AppDatabase db;
  final ReviewSession session;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final _reviews = ReviewService(widget.db);
  bool _revealed = false;
  bool _saving = false;

  Future<void> _answer({required bool correct}) async {
    final card = widget.session.current!;
    final grade = correct ? Grade.good : Grade.again;
    setState(() => _saving = true);
    await _reviews.record(card.id, grade);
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: _saving ? null : () => _answer(correct: false),
                  child: Text(l.answerWrong),
                ),
                const SizedBox(width: 16),
                FilledButton(
                  onPressed: _saving ? null : () => _answer(correct: true),
                  child: Text(l.answerCorrect),
                ),
              ],
            ),
          ],
        ],
      );
}
