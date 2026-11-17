import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../domain/anki/anki_collection.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/card_service.dart';
import '../domain/daily_queue_service.dart';
import '../domain/deck_service.dart';
import '../domain/export_service.dart';
import '../domain/import_service.dart';
import '../domain/lessons/lesson_file.dart';
import '../domain/lessons/lesson_import_service.dart';
import '../domain/rule_error.dart';
import '../domain/speech/speaking_round.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'anki_import_page.dart';
import 'cards_page.dart';
import 'catalog_page.dart';
import 'kana_page.dart';
import 'lessons_page.dart';
import 'review_page.dart';
import 'settings_page.dart';
import 'speaking_page.dart';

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
  DecksController(this._decks, this._import, this._queue);

  final DeckService _decks;
  final ImportService _import;
  final DailyQueueService _queue;
  List<Deck>? decks;

  /// DAY-08: cartões para hoje de cada deck, por id.
  Map<int, int> dueToday = const {};

  Future<void> load() async {
    final list = await _decks.list();
    dueToday = {for (final deck in list) deck.id: await _queue.countFor(deck.id)};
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

/// Lista de decks (DECK-01 a DECK-05).
class DecksPage extends StatefulWidget {
  const DecksPage({
    super.key,
    required this.db,
    required this.locale,
    required this.theme,
    required this.reading,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadCatalog = loadBundledCatalog,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
    this.openUrl = openExternalUrl,
  });

  final AppDatabase db;
  final LocaleController locale;
  final ThemeController theme;
  final ReadingSettings reading;
  final LessonPackLoader loadLessonPack;
  final CatalogLoader loadCatalog;
  final DeckFiles files;
  final ApkgRead readApkg;

  /// Os testes trocam o serviço para segurar a gravação.
  final AnkiImportService? ankiImport;
  final DateTime Function() now;
  final Random? random;
  final UrlOpener openUrl;

  @override
  State<DecksPage> createState() => _DecksPageState();
}

class _DecksPageState extends State<DecksPage> with WidgetsBindingObserver {
  late final _controller = DecksController(
    DeckService(widget.db),
    ImportService(widget.db),
    DailyQueueService(widget.db, now: widget.now),
  )..load();

  Timer? _midnight;
  bool _readingApkg = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightReload();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  /// DAY-08/DAY-09: o app pode ter ficado em segundo plano na virada do dia.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.load();
      _scheduleMidnightReload();
    }
  }

  /// DAY-09: com o app aberto, a contagem muda à meia-noite.
  void _scheduleMidnightReload() {
    _midnight?.cancel();
    final now = widget.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now) + const Duration(seconds: 1), () {
      _controller.load();
      _scheduleMidnightReload();
    });
  }

  Future<void> _createDeck() async {
    await showDialog<void>(
      context: context,
      builder: (_) => DeckFormDialog(onSave: _controller.create),
    );
  }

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

  /// DAY-08: a contagem do dia muda com a revisão e com os cartões editados.
  Future<void> _openDeck(Deck deck) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardsPage(db: widget.db, deck: deck, reading: widget.reading, now: widget.now, random: widget.random),
      ),
    );
    if (mounted) await _controller.load();
  }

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

  /// EXP-02/EXP-03: lê o arquivo escolhido; cancelar não muda nada.
  Future<void> _importDeck() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final file = await widget.files.open();
    if (file == null || !mounted) return;
    if (ApkgReader.isApkg(file.name)) return _importApkg(file.bytes);
    String message;
    try {
      final contents = utf8.decode(file.bytes, allowMalformed: true);
      if (LessonFile.isLessonFile(contents)) {
        // LFILE-01 a LFILE-04: a lição vai para o fim da lista de lições.
        final pack = await widget.loadLessonPack();
        final lesson = await LessonImportService(widget.db, pack, now: widget.now).importLesson(contents);
        message = l.lessonImported(lesson.title);
      } else {
        message = l.deckImported((await _controller.importFile(contents)).name);
      }
    } on RuleError catch (e) {
      message = ruleMessage(l, e);
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// ANKI-01, ANKI-05, ANKI-06: a tela de importação só abre com o que importar.
  /// IMP-02: durante a leitura, "Importar" fica desativado.
  /// IMP-03: no fim, mostra o resultado e os decks novos.
  Future<void> _importApkg(Uint8List bytes) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final service = widget.ankiImport ?? AnkiImportService(widget.db, now: widget.now);
    final AnkiCollection collection;
    final List<AnkiNoteTypePreview> previews;
    setState(() => _readingApkg = true);
    try {
      collection = await widget.readApkg(bytes);
      previews = service.preview(collection);
    } on RuleError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ruleMessage(l, e))));
      return;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.ankiImportFailed)));
      return;
    } finally {
      if (mounted) setState(() => _readingApkg = false);
    }
    final result = await navigator.push<AnkiImportResult>(
      MaterialPageRoute(
        builder: (_) => AnkiImportPage(collection: collection, previews: previews, service: service),
      ),
    );
    if (result == null || !mounted) return;
    await _controller.load();
    messenger.showSnackBar(
      SnackBar(content: Text(l.ankiImportResult(result.cards, result.decks, result.ignored))),
    );
  }

  /// LES-01: a lista de lições. Ao voltar, a revisão do dia pode ter mudado.
  Future<void> _openLessons() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LessonsPage(
        db: widget.db,
        reading: widget.reading,
        loadPack: widget.loadLessonPack,
        now: widget.now,
        random: widget.random,
        openUrl: widget.openUrl,
      ),
    ));
    await _controller.load();
  }

  /// NAV-01: a tela de kana. Ao voltar, a lista mostra o deck adicionado por ela.
  Future<void> _openKana() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => KanaPage(
        db: widget.db,
        reading: widget.reading,
        loadCatalog: widget.loadCatalog,
        now: widget.now,
        random: widget.random,
      ),
    ));
    await _controller.load();
  }

  /// CAT-01: o catálogo. Ao voltar, a lista mostra os decks adicionados.
  Future<void> _openCatalog() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CatalogPage(db: widget.db, loadCatalog: widget.loadCatalog, now: widget.now),
    ));
    await _controller.load();
  }

  /// FALA-03 a FALA-05: a rodada de fala com os cartões elegíveis, ou o aviso
  /// quando não há nenhum.
  Future<void> _speak(Deck deck) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final eligible = await CardService(widget.db).speakableCards(deck.id);
    if (eligible.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.speakNoEligible)));
      return;
    }
    final kanji = await catalogKanjiOf(deck, widget.loadCatalog);
    if (!mounted) return;
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => SpeakingPage(
        deck: deck,
        round: SpeakingRound.start(eligible, random: widget.random, kanji: kanji),
        reading: widget.reading,
        kanji: kanji,
      ),
    ));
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
        actions: [
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: l.lessonsTitle,
            onPressed: _openLessons,
          ),
          IconButton(
            icon: const Icon(Icons.translate),
            tooltip: l.kanaTitle,
            onPressed: _openKana,
          ),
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
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l.settings,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsPage(
                  locale: widget.locale,
                  theme: widget.theme,
                  reading: widget.reading,
                  loadLessonPack: widget.loadLessonPack,
                  loadCatalog: widget.loadCatalog,
                ),
              ),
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
                      // FALA-01, FALA-02: só decks em japonês.
                      if (deck.language == DeckLanguage.ja)
                        IconButton(
                          icon: const Icon(Icons.mic),
                          tooltip: l.speak,
                          onPressed: () => _speak(deck),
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
