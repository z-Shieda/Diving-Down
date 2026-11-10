import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/deck_service.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'cards_page.dart';
import 'settings_page.dart';

/// Nome do idioma do deck na língua da interface.
String languageLabel(AppLocalizations l, DeckLanguage language) => switch (language) {
      DeckLanguage.ja => l.languageJa,
      DeckLanguage.en => l.languageEn,
      DeckLanguage.pt => l.languagePt,
    };

/// Estado da lista de decks. As regras ficam na [DeckService].
class DecksController extends ChangeNotifier {
  DecksController(this._decks);

  final DeckService _decks;
  List<Deck>? decks;

  Future<void> load() async {
    decks = await _decks.list();
    notifyListeners();
  }

  /// Devolve o erro de regra, ou `null` quando o deck foi criado.
  Future<RuleError?> create(String name, DeckLanguage? language) async {
    try {
      await _decks.create(name, language);
    } on RuleError catch (e) {
      return e;
    }
    await load();
    return null;
  }
}

/// Lista de decks (DECK-01 a DECK-05).
class DecksPage extends StatefulWidget {
  const DecksPage({super.key, required this.db, required this.locale});

  final AppDatabase db;
  final LocaleController locale;

  @override
  State<DecksPage> createState() => _DecksPageState();
}

class _DecksPageState extends State<DecksPage> {
  late final _controller = DecksController(DeckService(widget.db))..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _createDeck() async {
    await showDialog<void>(
      context: context,
      builder: (_) => DeckFormDialog(onSave: _controller.create),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.decksTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l.settings,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsPage(locale: widget.locale)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createDeck,
        icon: const Icon(Icons.add),
        label: Text(l.createDeck),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final decks = _controller.decks;
          if (decks == null) return const Center(child: CircularProgressIndicator());
          if (decks.isEmpty) return Center(child: Text(l.noDecksYet));
          return ListView(
            children: [
              for (final deck in decks)
                ListTile(
                  title: Text(deck.name),
                  subtitle: Text(languageLabel(l, deck.language)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => CardsPage(db: widget.db, deck: deck)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Formulário de criar deck: nome e idioma.
class DeckFormDialog extends StatefulWidget {
  const DeckFormDialog({super.key, required this.onSave});

  /// Devolve o erro de regra, ou `null` quando salvou.
  final Future<RuleError?> Function(String name, DeckLanguage? language) onSave;

  @override
  State<DeckFormDialog> createState() => _DeckFormDialogState();
}

class _DeckFormDialogState extends State<DeckFormDialog> {
  final _name = TextEditingController();
  DeckLanguage? _language;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final error = await widget.onSave(_name.text, _language);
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
      title: Text(l.createDeck),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l.deckName),
          ),
          const SizedBox(height: 16),
          Text(l.deckLanguage),
          Wrap(
            spacing: 8,
            children: [
              for (final language in DeckLanguage.values)
                ChoiceChip(
                  label: Text(languageLabel(l, language)),
                  selected: _language == language,
                  onSelected: (_) => setState(() => _language = language),
                ),
            ],
          ),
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
