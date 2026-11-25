import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/database.dart' hide StudyDays;
import '../domain/anki/anki_collection.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/daily_queue_service.dart';
import '../domain/deck_service.dart';
import '../domain/export_service.dart';
import '../domain/import_service.dart';
import '../domain/stats/streak.dart';
import '../domain/stats/study_days.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'deck_actions.dart';
import 'catalog_page.dart';
import 'lessons_page.dart';
import 'settings_page.dart';

/// Nome do idioma do deck na língua da interface.
String languageLabel(AppLocalizations l, DeckLanguage language) => switch (language) {
      DeckLanguage.ja => l.languageJa,
      DeckLanguage.en => l.languageEn,
      DeckLanguage.pt => l.languagePt,
    };

/// Arquivo escolhido no seletor.
class DeckFile {
  const DeckFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Lê um `.apkg`. Os testes trocam a leitura em isolate por uma que controlam.
typedef ApkgRead = Future<AnkiCollection> Function(Uint8List bytes);

/// Escolher e salvar arquivos de deck. A tela recebe esta interface para os
/// testes simularem o seletor do sistema.
abstract interface class DeckFiles {
  /// Arquivo escolhido, ou `null` quando o usuário cancela.
  Future<DeckFile?> open();

  /// Salva [contents]; devolve `false` quando o usuário cancela.
  Future<bool> save(String fileName, String contents);
}

/// [DeckFiles] com o seletor do sistema (`file_picker`), no Android e no Windows.
class FilePickerDeckFiles implements DeckFiles {
  const FilePickerDeckFiles();

  @override
  Future<DeckFile?> open() async {
    // O Android filtra por tipo MIME e não conhece `.apkg`: com o filtro, só o
    // `.json` ficaria selecionável.
    final file = Platform.isAndroid
        ? await FilePicker.pickFile()
        : await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['json', 'apkg']);
    if (file == null) return null;
    return DeckFile(file.name, await file.readAsBytes());
  }

  @override
  Future<bool> save(String fileName, String contents) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: utf8.encode(contents),
      mimeType: 'application/json',
    );
    return saved != null;
  }
}

/// Estado da lista de decks. As regras ficam na [DeckService].
class DecksController extends ChangeNotifier {
  DecksController(this._decks, this._import, this._queue, {this.studyDays});

  final DeckService _decks;
  final ImportService _import;
  final DailyQueueService _queue;
  final StudyDays? studyDays;
  List<Deck>? decks;

  /// SEQ-06, SEQ-08: a sequência de dias, relida junto com os decks; nula sem [StudyDays].
  Streak? streak;

  /// DAY-08: cartões para hoje de cada deck, por id.
  Map<int, int> dueToday = const {};

  Future<void> load() async {
    final list = await _decks.list();
    dueToday = {for (final deck in list) deck.id: await _queue.countFor(deck.id)};
    streak = await studyDays?.streak();
    decks = list;
    notifyListeners();
  }

  /// Devolve o erro de regra, ou `null` quando o deck foi criado.
  Future<RuleError?> create(String name, DeckLanguage? language) =>
      _run(() => _decks.create(name, language));

  /// EDIT-04: devolve o erro de regra, ou `null` quando renomeou.
  Future<RuleError?> rename(int id, String name) => _run(() => _decks.rename(id, name));

  /// NEW-02/NEW-03: devolve o erro de regra, ou `null` quando salvou.
  Future<RuleError?> setNewCardsPerDay(int id, String text) =>
      _run(() => _decks.setNewCardsPerDay(id, text));

  /// EXP-02 a EXP-05: cria o deck do arquivo; lança [RuleError] se o arquivo é inválido.
  Future<Deck> importFile(String contents) async {
    final deck = await _import.importDeck(contents);
    await load();
    return deck;
  }

  /// EDIT-05: apaga o deck com os cartões e as revisões.
  Future<void> delete(int id) async {
    await _decks.delete(id);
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

enum _DeckAction { rename, newCardsLimit, export, delete }

/// As rodadas do menu "Atividades" do deck (DIG-19).
enum _DeckRound { speak, listen, type }

/// Lista de decks (DECK-01 a DECK-05). Os números vêm do [controller] da
/// moldura, o mesmo do Início (LOBBY-10, LOBBY-16).
class DecksPage extends StatefulWidget {
  const DecksPage({
    super.key,
    required this.controller,
    required this.db,
    required this.reading,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadCatalog = loadBundledCatalog,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
  });

  final DecksController controller;
  final AppDatabase db;
  final ReadingSettings reading;
  final LessonPackLoader loadLessonPack;
  final CatalogLoader loadCatalog;
  final DeckFiles files;
  final ApkgRead readApkg;

  /// Os testes trocam o serviço para segurar a gravação.
  final AnkiImportService? ankiImport;
  final DateTime Function() now;
  final Random? random;

  @override
  State<DecksPage> createState() => _DecksPageState();
}

class _DecksPageState extends State<DecksPage> {
  DecksController get _controller => widget.controller;

  bool _readingApkg = false;

  Future<void> _createDeck() => createDeck(context, _controller);

  Future<void> _renameDeck(Deck deck) async {
    await showDialog<void>(
      context: context,
      builder: (_) => RenameDeckDialog(
        name: deck.name,
        onSave: (name) => _controller.rename(deck.id, name),
      ),
    );
  }

  Future<void> _editNewCardsLimit(Deck deck) async {
    await showDialog<void>(
      context: context,
      builder: (_) => NewCardsLimitDialog(
        limit: deck.newCardsPerDay,
        onSave: (text) => _controller.setNewCardsPerDay(deck.id, text),
      ),
    );
  }

  Future<void> _openDeck(Deck deck) => openDeck(context, deck,
      controller: _controller, db: widget.db, reading: widget.reading, now: widget.now, random: widget.random);

  /// EXP-01: grava o arquivo do deck onde o usuário escolher.
  Future<void> _exportDeck(Deck deck) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final contents = await ExportService(widget.db).exportDeck(deck.id);
    final fileName = '${deck.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}.json';
    if (await widget.files.save(fileName, contents)) {
      messenger.showSnackBar(SnackBar(content: Text(l.deckExported)));
    }
  }

  Future<void> _importDeck() => importDeckFile(
        context,
        controller: _controller,
        db: widget.db,
        files: widget.files,
        loadLessonPack: widget.loadLessonPack,
        readApkg: widget.readApkg,
        ankiImport: widget.ankiImport,
        now: widget.now,
        onReading: (reading) {
          if (mounted) setState(() => _readingApkg = reading);
        },
      );

  /// CAT-01: o catálogo. Ao voltar, a lista mostra os decks adicionados.
  Future<void> _openCatalog() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CatalogPage(db: widget.db, loadCatalog: widget.loadCatalog, now: widget.now),
    ));
    await _controller.load();
  }

  Future<void> _speak(Deck deck) => startSpeaking(context, deck,
      db: widget.db, reading: widget.reading, loadCatalog: widget.loadCatalog, random: widget.random);

  /// OUVIR-18: ao voltar, a contagem do dia mostra as revisões gravadas.
  Future<void> _listen(Deck deck) async {
    await startListening(context, deck, db: widget.db, random: widget.random, now: widget.now);
    if (mounted) await _controller.load();
  }

  /// DIG-19: ao voltar, a contagem do dia mostra as revisões gravadas.
  Future<void> _type(Deck deck) async {
    await startTyping(context, deck,
        db: widget.db, loadCatalog: widget.loadCatalog, random: widget.random, now: widget.now);
    if (mounted) await _controller.load();
  }

  /// DIG-19: o menu "Atividades" junto do [button], com as rodadas do deck.
  Future<void> _activities(BuildContext button, Deck deck) async {
    final l = AppLocalizations.of(context);
    final box = button.findRenderObject()! as RenderBox;
    final overlay = Navigator.of(button).overlay!.context.findRenderObject()! as RenderBox;
    final round = await showMenu<_DeckRound>(
      context: button,
      position: RelativeRect.fromRect(
        Rect.fromPoints(
          box.localToGlobal(Offset.zero, ancestor: overlay),
          box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
        ),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(value: _DeckRound.speak, child: Text(l.lobbySpeakingRound)),
        PopupMenuItem(value: _DeckRound.listen, child: Text(l.listenRound)),
        PopupMenuItem(value: _DeckRound.type, child: Text(l.typeRound)),
      ],
    );
    switch (round) {
      case _DeckRound.speak:
        await _speak(deck);
      case _DeckRound.listen:
        await _listen(deck);
      case _DeckRound.type:
        await _type(deck);
      case null:
    }
  }

  /// EDIT-05: só apaga depois da confirmação.
  Future<void> _deleteDeck(Deck deck) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.deleteDeckQuestion(deck.name)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.delete)),
        ],
      ),
    );
    if (confirmed ?? false) await _controller.delete(deck.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.decksTitle),
        bottom: _readingApkg
            ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator())
            : null,
        // LOBBY-08: só o que é de decks; Lições, Kana e Configurações ficam na navegação.
        actions: [
          IconButton(
            icon: const Icon(Icons.file_open),
            tooltip: l.importDeck,
            onPressed: _readingApkg ? null : _importDeck,
          ),
          IconButton(
            icon: const Icon(Icons.library_add),
            tooltip: l.catalogTitle,
            onPressed: _openCatalog,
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
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(languageLabel(l, deck.language)),
                      Text(l.dueToday(_controller.dueToday[deck.id]!)),
                    ],
                  ),
                  onTap: () => _openDeck(deck),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // DIG-19 (AD-014): as rodadas do deck em japonês num só
                      // botão, para o nome do deck caber e o toque na linha abrir o deck.
                      if (deck.language == DeckLanguage.ja)
                        Builder(
                          builder: (button) => IconButton(
                            icon: const Icon(Icons.play_circle_outline),
                            tooltip: l.deckActivities,
                            onPressed: () => _activities(button, deck),
                          ),
                        ),
                      PopupMenuButton<_DeckAction>(
                        onSelected: (action) => switch (action) {
                          _DeckAction.rename => _renameDeck(deck),
                          _DeckAction.newCardsLimit => _editNewCardsLimit(deck),
                          _DeckAction.export => _exportDeck(deck),
                          _DeckAction.delete => _deleteDeck(deck),
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: _DeckAction.rename, child: Text(l.rename)),
                          PopupMenuItem(
                            value: _DeckAction.newCardsLimit,
                            child: Text(l.newCardsPerDay),
                          ),
                          PopupMenuItem(value: _DeckAction.export, child: Text(l.exportDeck)),
                          PopupMenuItem(value: _DeckAction.delete, child: Text(l.delete)),
                        ],
                      ),
                    ],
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

/// Formulário do limite de cartões novos do deck (NEW-02, NEW-03).
class NewCardsLimitDialog extends StatefulWidget {
  const NewCardsLimitDialog({super.key, required this.limit, required this.onSave});

  final int limit;

  /// Devolve o erro de regra, ou `null` quando salvou.
  final Future<RuleError?> Function(String text) onSave;

  @override
  State<NewCardsLimitDialog> createState() => _NewCardsLimitDialogState();
}

class _NewCardsLimitDialogState extends State<NewCardsLimitDialog> {
  late final _limit = TextEditingController(text: '${widget.limit}');
  String? _error;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final error = await widget.onSave(_limit.text);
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
      title: Text(l.newCardsLimitTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _limit,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.newCardsPerDay),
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

/// Formulário de renomear deck (EDIT-04).
class RenameDeckDialog extends StatefulWidget {
  const RenameDeckDialog({super.key, required this.name, required this.onSave});

  final String name;

  /// Devolve o erro de regra, ou `null` quando salvou.
  final Future<RuleError?> Function(String name) onSave;

  @override
  State<RenameDeckDialog> createState() => _RenameDeckDialogState();
}

class _RenameDeckDialogState extends State<RenameDeckDialog> {
  late final _name = TextEditingController(text: widget.name);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final error = await widget.onSave(_name.text);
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
      title: Text(l.renameDeck),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l.deckName),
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
