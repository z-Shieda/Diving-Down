import 'dart:math';

import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/card_service.dart';
import '../domain/daily_queue_service.dart';
import '../domain/review_session.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'review_page.dart';
import 'settings_page.dart';

/// Estado da lista de cartões de um deck. As regras ficam na [CardService].
class CardsController extends ChangeNotifier {
  CardsController(this._cards, this.deckId);

  final CardService _cards;
  final int deckId;
  List<Card>? cards;

  Future<void> load() async {
    cards = await _cards.listByDeck(deckId);
    notifyListeners();
  }

  /// Devolve o erro de regra, ou `null` quando o cartão foi salvo.
  Future<RuleError?> add(String front, String back, String reading) =>
      _run(() => _cards.add(deckId, front, back, reading));

  Future<RuleError?> update(int id, String front, String back, String reading) =>
      _run(() => _cards.update(id, front, back, reading));

  Future<void> delete(int id) async {
    await _cards.delete(id);
    await load();
  }

  Future<RuleError?> _run(Future<void> Function() action) async {
    try {
      await action();
    } on RuleError catch (e) {
      return e;
    }
    await load();
    return null;
  }
}

/// Cartões do deck: adicionar, editar e apagar (CARD-01 a CARD-03, EDIT-01 a EDIT-03).
class CardsPage extends StatefulWidget {
  const CardsPage({
    super.key,
    required this.db,
    required this.deck,
    required this.reading,
    this.now = DateTime.now,
    this.random,
  });

  final AppDatabase db;
  final Deck deck;
  final ReadingSettings reading;
  final DateTime Function() now;
  final Random? random;

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  late final _controller = CardsController(CardService(widget.db), widget.deck.id)..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addCard() => showDialog<void>(
        context: context,
        builder: (_) => CardFormDialog(onSave: _controller.add),
      );

  Future<void> _editCard(Card card) => showDialog<void>(
        context: context,
        builder: (_) => CardFormDialog(
          card: card,
          onSave: (front, back, reading) => _controller.update(card.id, front, back, reading),
        ),
      );

  /// DAY-01: revisa a fila do dia. Com a fila vazia, oferece o treino livre com
  /// todos os cartões (DAY-04, DAY-05). REV-01: sem cartões a [ReviewSession]
  /// recusa e a tela mostra o motivo.
  Future<void> _startReview() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final deckId = widget.deck.id;
    final queue = await DailyQueueService(widget.db, now: widget.now).queueFor(deckId);
    final practice = queue.isEmpty;
    final ReviewSession session;
    try {
      session = ReviewSession(
        practice ? await CardService(widget.db).listByDeck(deckId) : queue,
        random: widget.random,
      );
    } on RuleError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ruleMessage(l, e))));
      return;
    }
    if (!mounted) return;
    if (practice && !await _confirmPractice()) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ReviewPage(db: widget.db, session: session, reading: widget.reading, practice: practice, now: widget.now),
      ),
    );
  }

  /// DAY-04: avisa que não há nada para hoje e oferece o treino livre.
  Future<bool> _confirmPractice() async {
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

  /// EDIT-02: só apaga depois da confirmação.
  Future<void> _deleteCard(Card card) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.deleteCardQuestion),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.delete)),
        ],
      ),
    );
    if (confirmed ?? false) await _controller.delete(card.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.name),
        actions: [
          TextButton.icon(
            onPressed: _startReview,
            icon: const Icon(Icons.school),
            label: Text(l.review),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCard,
        icon: const Icon(Icons.add),
        label: Text(l.addCard),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final cards = _controller.cards;
          if (cards == null) return const Center(child: CircularProgressIndicator());
          if (cards.isEmpty) return Center(child: Text(l.noCardsYet));
          return ListView(
            children: [
              for (final card in cards)
                ListTile(
                  title: Text(card.front),
                  subtitle: Text([?card.reading, card.back].join(' · ')),
                  onTap: () => _editCard(card),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l.delete,
                    onPressed: () => _deleteCard(card),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Formulário de cartão: frente, verso e leitura opcional.
class CardFormDialog extends StatefulWidget {
  const CardFormDialog({super.key, this.card, required this.onSave});

  /// Cartão em edição, ou `null` para um cartão novo.
  final Card? card;

  /// Devolve o erro de regra, ou `null` quando salvou.
  final Future<RuleError?> Function(String front, String back, String reading) onSave;

  @override
  State<CardFormDialog> createState() => _CardFormDialogState();
}

class _CardFormDialogState extends State<CardFormDialog> {
  late final _front = TextEditingController(text: widget.card?.front);
  late final _back = TextEditingController(text: widget.card?.back);
  late final _reading = TextEditingController(text: widget.card?.reading);
  String? _error;

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    _reading.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final error = await widget.onSave(_front.text, _back.text, _reading.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = ruleMessage(l, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.card == null ? l.addCard : l.editCard),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _front,
            autofocus: true,
            decoration: InputDecoration(labelText: l.cardFront),
          ),
          TextField(controller: _reading, decoration: InputDecoration(labelText: l.cardReading)),
          TextField(controller: _back, decoration: InputDecoration(labelText: l.cardBack)),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
