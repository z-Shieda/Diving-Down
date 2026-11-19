import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/card_service.dart';
import '../domain/daily_queue_service.dart';
import '../domain/review_session.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'review_page.dart';
import 'settings_page.dart';

/// DAY-01: revisa a fila do dia do deck [deckId]. Com a fila vazia, oferece o
/// treino livre com todos os cartões (DAY-04, DAY-05). REV-01: sem cartões a
/// [ReviewSession] recusa e a tela mostra o motivo. Usado pela lista de
/// cartões e pela tela de kana (DECK-03). Devolve `true` só quando a sessão
/// terminou e o usuário tocou em "Concluir" (LOBBY-12, LOBBY-14).
Future<bool> startDeckReview(
  BuildContext context, {
  required AppDatabase db,
  required int deckId,
  required ReadingSettings reading,
  DateTime Function() now = DateTime.now,
  Random? random,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final queue = await DailyQueueService(db, now: now).queueFor(deckId);
  final practice = queue.isEmpty;
  final ReviewSession session;
  try {
    session = ReviewSession(
      practice ? await CardService(db).listByDeck(deckId) : queue,
      random: random,
    );
  } on RuleError catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(ruleMessage(l, e))));
    return false;
  }
  if (!context.mounted) return false;
  if (practice && !await _confirmPractice(context)) return false;
  if (!context.mounted) return false;
  final finished = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => ReviewPage(db: db, session: session, reading: reading, practice: practice, now: now),
    ),
  );
  return finished ?? false;
}

/// DAY-04: avisa que não há nada para hoje e oferece o treino livre.
Future<bool> _confirmPractice(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(l.nothingToReviewToday),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.reviewEverything),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
