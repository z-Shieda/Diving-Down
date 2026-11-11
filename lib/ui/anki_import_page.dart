import 'package:flutter/material.dart';

import '../data/database.dart' show DeckLanguage;
import '../domain/anki/anki_collection.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'decks_page.dart' show languageLabel;

/// Tela de importação do Anki: campos e idioma (MAP-01 a MAP-07). As regras
/// ficam na [AnkiImportService].
class AnkiImportPage extends StatefulWidget {
  const AnkiImportPage({
    super.key,
    required this.collection,
    required this.previews,
    required this.service,
  });

  final AnkiCollection collection;
  final List<AnkiNoteTypePreview> previews;
  final AnkiImportService service;

  @override
  State<AnkiImportPage> createState() => _AnkiImportPageState();
}

class _AnkiImportPageState extends State<AnkiImportPage> {
  late final _mapping = {for (final type in widget.previews) type.noteTypeId: type.suggested};
  DeckLanguage? _language;
  String? _error;

  /// IMP-02: enquanto for `true`, a tela não aceita outra importação nem sair.
  bool _importing = false;

  Future<void> _confirm() async {
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _importing = true;
      _error = null;
    });
    String error;
    try {
      navigator.pop(await widget.service.importWith(widget.collection, _mapping, _language));
      return;
    } on RuleError catch (e) {
      error = ruleMessage(l, e);
    } catch (_) {
      // IMP-01: a transação já desfez tudo.
      error = l.ankiImportFailed;
    }
    if (!mounted) return;
    setState(() {
      _importing = false;
      _error = error;
    });
  }

  Widget _selector({
    required String id,
    required String label,
    required AnkiNoteTypePreview type,
    required int? value,
    required AnkiFieldMapping Function(int? choice) update,
  }) {
    final l = AppLocalizations.of(context);
    Widget text(String s) => Text(s, maxLines: 1, overflow: TextOverflow.ellipsis);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DropdownButtonFormField<int?>(
        key: ValueKey('anki-$id-${type.noteTypeId}'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          DropdownMenuItem(value: null, child: text(l.ankiFieldNone)),
          for (final (index, field) in type.fields.indexed)
            DropdownMenuItem(value: index, child: text(field.name)),
        ],
        onChanged: (choice) => setState(() => _mapping[type.noteTypeId] = update(choice)),
      ),
    );
  }

  Widget _block(AnkiNoteTypePreview type) {
    final l = AppLocalizations.of(context);
    final fields = _mapping[type.noteTypeId]!;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(type.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final field in type.fields) Text('${field.name}: ${field.example}'),
            _selector(
              id: 'front',
              label: l.cardFront,
              type: type,
              value: fields.front,
              update: (choice) => AnkiFieldMapping(front: choice, back: fields.back, reading: fields.reading),
            ),
            _selector(
              id: 'back',
              label: l.cardBack,
              type: type,
              value: fields.back,
              update: (choice) => AnkiFieldMapping(front: fields.front, back: choice, reading: fields.reading),
            ),
            _selector(
              id: 'reading',
              label: l.cardReading,
              type: type,
              value: fields.reading,
              update: (choice) => AnkiFieldMapping(front: fields.front, back: fields.back, reading: choice),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: !_importing,
      child: Scaffold(
        appBar: AppBar(title: Text(l.ankiImportTitle)),
        body: Column(
          children: [
            Expanded(
              // Os campos escolhidos não mudam com a gravação em andamento.
              child: IgnorePointer(
                ignoring: _importing,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                      for (final type in widget.previews) _block(type),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      const SizedBox(height: 8),
                    ],
                    if (_importing) ...[
                      Row(
                        children: [
                          const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(l.ankiImporting)),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: _importing ? null : () => Navigator.of(context).pop(),
                          child: Text(l.cancel),
                        ),
                        FilledButton(onPressed: _importing ? null : _confirm, child: Text(l.ankiImportConfirm)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
