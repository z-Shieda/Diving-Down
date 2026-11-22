import 'package:flutter/material.dart';

import '../domain/writing/segmenter.dart';
import '../domain/writing/translator.dart';
import '../domain/writing/writing_history_service.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'hidden_block.dart';
import 'lessons_page.dart';

/// A frase do livro: a linha com Apagar e Limpar frase, o palavra por palavra (offline) e a
/// tradução do Google dentro do app, com o Google Tradutor de reserva (FRASE-01 a FRASE-17).
class WritingSentence extends StatefulWidget {
  const WritingSentence({
    super.key,
    required this.sentence,
    required this.onChanged,
    required this.segmenter,
    required this.translator,
    required this.history,
    required this.hide,
    required this.now,
    required this.openUrl,
  });

  final String sentence;
  final ValueChanged<String> onChanged;
  final Segmenter segmenter;
  final Translator translator;
  final WritingHistoryService history;

  /// "Esconder traduções" ligado: leituras e significados cobertos (HIDE-05).
  final bool hide;
  final DateTime Function() now;
  final UrlOpener openUrl;

  @override
  State<WritingSentence> createState() => _WritingSentenceState();
}

class _WritingSentenceState extends State<WritingSentence> {
  late List<WordPiece> _pieces = widget.segmenter.split(widget.sentence);
  String? _translation;
  bool _failed = false;
  bool _busy = false;

  /// Cada mudança da frase invalida a tradução em curso (FRASE-17).
  int _version = 0;

  @override
  void didUpdateWidget(WritingSentence old) {
    super.didUpdateWidget(old);
    if (old.sentence != widget.sentence) {
      _version++;
      _pieces = widget.segmenter.split(widget.sentence);
      _translation = null;
      _failed = false;
      _busy = false;
    }
  }

  /// FRASE-02: tira o último caractere (por rune: 𠮟 fica inteiro).
  void _backspace() {
    final runes = widget.sentence.runes.toList();
    widget.onChanged(String.fromCharCodes(runes.take(runes.length - 1)));
  }

  /// FRASE-10, FRASE-11: guarda a frase e esvazia a linha.
  Future<void> _clear() async {
    await widget.history.saveSentence(widget.sentence, widget.now());
    widget.onChanged('');
  }

  /// FRASE-08, FRASE-10, EDGE-04.
  Future<void> _translate() async {
    final sentence = widget.sentence;
    final version = _version;
    setState(() {
      _busy = true;
      _failed = false;
      _translation = null;
    });
    await widget.history.saveSentence(sentence, widget.now());
    String? result;
    try {
      result = await widget.translator.translate(sentence);
    } on Object {
      result = null;
    }
    if (!mounted || version != _version) return;
    setState(() {
      _busy = false;
      _translation = result;
      _failed = result == null;
    });
  }

  /// FRASE-16, EDGE-06.
  Future<void> _openTranslator() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).writingOpenTranslatorFailed;
    final opened = await widget.openUrl(externalTranslateUri(widget.sentence));
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final empty = widget.sentence.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!empty)
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.sentence,
                  key: const ValueKey('writing-sentence'),
                  style: kanjiSerif().copyWith(fontSize: 26, color: theme.colorScheme.onSurface),
                ),
              ),
              IconButton(icon: const Icon(Icons.backspace_outlined), tooltip: l.writingBackspace, onPressed: _backspace),
            ],
          ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton.tonal(onPressed: empty || _busy ? null : _translate, child: Text(l.writingTranslate)),
            if (!empty) TextButton(onPressed: _openTranslator, child: Text(l.writingOpenTranslator)),
            if (!empty) TextButton(onPressed: _clear, child: Text(l.writingClearSentence)),
          ],
        ),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
        if (_translation != null)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_translation!, key: const ValueKey('writing-translation'), style: theme.textTheme.titleMedium),
            ),
          ),
        if (_failed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.writingTranslateFailed, style: TextStyle(color: theme.colorScheme.error)),
          ),
        if (!empty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              key: const ValueKey('writing-words'),
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, p) in _pieces.indexed)
                  _WordCard(key: ValueKey(('word', _version, i)), piece: p, hide: widget.hide),
              ],
            ),
          ),
      ],
    );
  }
}

/// Uma palavra da frase: escrita, forma do dicionário, kana, romaji e significado (FRASE-03).
class _WordCard extends StatelessWidget {
  const _WordCard({super.key, required this.piece, required this.hide});

  final WordPiece piece;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = piece;
    final meaning = p.meaningIsEnglish ? '${p.meaning} ${l.writingEnglishTag}' : p.meaning;
    return Container(
      key: const ValueKey('writing-word'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(p.surface, style: kanjiSerif().copyWith(fontSize: 20, color: theme.colorScheme.onSurface)),
          if (p.dictionaryForm.isNotEmpty && p.dictionaryForm != p.surface) Text('(${p.dictionaryForm})'),
          if (p.kana.isNotEmpty) HiddenBlock(hidden: hide, child: Text(p.kana)),
          if (p.romaji.isNotEmpty) HiddenBlock(hidden: hide, child: Text(p.romaji)),
          if (p.meaning.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: HiddenBlock(hidden: hide, child: Text(meaning)),
            ),
        ],
      ),
    );
  }
}
