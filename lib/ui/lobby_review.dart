import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/lobby_summary.dart';
import '../l10n/app_localizations.dart';
import 'deck_review_launcher.dart';
import 'decks_page.dart';
import 'settings_page.dart';

/// "Revisar" do Início: um deck após o outro (LOBBY-11 a LOBBY-14).
///
/// Revisa o deck com mais cartões para hoje. Quando a sessão termina e outro
/// deck ainda tem cartões, oferece "Revisar o próximo deck" ou "Voltar ao
/// início"; sem próximo, ou saindo no meio, volta ao Início sem oferta.
Future<void> reviewChain(
  BuildContext context, {
  required DecksController controller,
  required AppDatabase db,
  required ReadingSettings reading,
  DateTime Function() now = DateTime.now,
  Random? random,
}) async {
  var deck = LobbySummary(controller.decks ?? const [], controller.dueToday).nextToReview;
  while (deck != null) {
    final finished = await startDeckReview(context, db: db, deckId: deck.id, reading: reading, now: now, random: random);
    await controller.load();
    if (!finished || !context.mounted) return;
    final summary = LobbySummary(controller.decks!, controller.dueToday);
    final next = summary.nextToReview;
    if (next == null || !await _offerNext(context, next.name, summary.dueOf(next))) return;
    if (!context.mounted) return;
    deck = next;
  }
}

/// LOBBY-12: o próximo deck com o nome e o número de cartões.
Future<bool> _offerNext(BuildContext context, String name, int count) async {
  final l = AppLocalizations.of(context);
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(l.lobbyNextDeck(name, count)),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.lobbyBackToHome)),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.lobbyReviewNextDeck)),
      ],
    ),
  );
  return accepted ?? false;
}
