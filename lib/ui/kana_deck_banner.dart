import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart' show AppDatabase, Deck;
import '../domain/catalog/catalog.dart';
import '../domain/catalog/catalog_service.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'deck_review_launcher.dart';
import 'settings_page.dart';

/// Aviso do deck do alfabeto: "Adicionar deck" sem o deck (DECK-01, DECK-02, DECK-04,
/// STATE-10) e "Revisar deck" com ele (DECK-03). [onChanged] relê o progresso.
class KanaDeckBanner extends StatefulWidget {
  const KanaDeckBanner({
    super.key,
    required this.db,
    required this.catalogDeck,
    required this.deck,
    required this.reading,
    required this.onChanged,
    this.now = DateTime.now,
    this.random,
  });

  final AppDatabase db;
  final CatalogDeck catalogDeck;

  /// O deck adicionado do catálogo, ou nulo.
  final Deck? deck;
  final ReadingSettings reading;
  final Future<void> Function() onChanged;
  final DateTime Function() now;
  final Random? random;

  @override
  State<KanaDeckBanner> createState() => _KanaDeckBannerState();
}

class _KanaDeckBannerState extends State<KanaDeckBanner> {
  bool _adding = false;

  /// DECK-02: mesma adição de "Conteúdo pronto"; DECK-04: a falha mantém o aviso.
  Future<void> _add() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding = true);
    String? message;
    try {
      final created = await CatalogService(widget.db, now: widget.now)
          .add(widget.catalogDeck, catalogDeckName(l, widget.catalogDeck));
      message = l.catalogDeckAdded(created.name);
    } on RuleError {
      // Já adicionado por outra tela: a releitura mostra "Revisar deck".
    } catch (_) {
      message = l.catalogAddFailed;
    }
    await widget.onChanged();
    if (mounted) setState(() => _adding = false);
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// DECK-03: a revisão de hoje do deck, como na lista de decks.
  Future<void> _review(Deck deck) async {
    await startDeckReview(
      context,
      db: widget.db,
      deckId: deck.id,
      reading: widget.reading,
      now: widget.now,
      random: widget.random,
    );
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final deck = widget.deck;
    if (deck != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonalIcon(
          icon: const Icon(Icons.style),
          label: Text(l.kanaReviewDeck),
          onPressed: () => _review(deck),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.kanaDeckMissing(catalogDeckName(l, widget.catalogDeck))),
            const SizedBox(height: 8),
            FilledButton(onPressed: _adding ? null : _add, child: Text(l.kanaAddDeck)),
          ],
        ),
      ),
    );
  }
}
