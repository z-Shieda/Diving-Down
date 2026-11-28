import 'package:flutter/material.dart' hide Ink;
import 'package:flutter/services.dart';

import '../data/database.dart';
import '../data/google_handwriting.dart';
import '../data/google_translator.dart';
import '../data/http.dart';
import '../domain/writing/fallback_recognizer.dart';
import '../domain/writing/kanji_dictionary.dart';
import '../domain/writing/offline_recognizer.dart';
import '../domain/writing/recognizer.dart';
import '../domain/writing/segmenter.dart';
import '../domain/writing/stroke_library.dart';
import '../domain/writing/translator.dart';
import '../domain/writing/word_dictionary.dart';
import '../domain/writing/writing_history_service.dart';
import '../l10n/app_localizations.dart';
import 'app.dart';
import 'kanji_info_sheet.dart';
import 'lessons_page.dart';
import 'settings_page.dart';
import 'writing_canvas.dart';
import 'writing_history_page.dart';
import 'writing_sentence.dart';
import 'studied_scope.dart';

/// Tudo de que a escrita precisa: dados embutidos, reconhecimento e tradução.
class WritingKit {
  const WritingKit({
    required this.strokes,
    required this.kanji,
    required this.segmenter,
    required this.recognizer,
    required this.translator,
  });

  final StrokeLibrary strokes;
  final KanjiDictionary kanji;
  final Segmenter segmenter;
  final FallbackRecognizer recognizer;
  final Translator translator;
}

/// Carrega o [WritingKit]. Os testes passam um com reconhecedor e tradutor falsos.
typedef WritingKitLoader = Future<WritingKit> Function();

Future<WritingKit>? _bundled;

/// Os dados de `assets/writing/` e as lições (FRASE-04), lidos uma vez; reconhecimento do Google
/// com o offline de reserva (AD-013) e tradução do Google.
Future<WritingKit> loadBundledWritingKit() => _bundled ??= () async {
  final bin = await rootBundle.load('assets/writing/strokes_v1.bin');
  final strokes = StrokeLibrary.parse(
    ByteData.sublistView(
      bin.buffer.asUint8List(bin.offsetInBytes, bin.lengthInBytes),
    ),
  );
  final kanji = KanjiDictionary.parse(
    await loadAssetText('assets/writing/kanji_v1.json'),
  );
  final pack = await loadBundledLessonPack();
  final words = WordDictionary.build(
    jmdictJson: await loadAssetText('assets/writing/words_v1.json'),
    lessonWords: [for (final l in pack.lessons) ...l.words],
  );
  return WritingKit(
    strokes: strokes,
    kanji: kanji,
    segmenter: Segmenter(words, kanji),
    recognizer: FallbackRecognizer(
      GoogleHandwriting(ioPost),
      IsolateOfflineRecognizer(OfflineRecognizer(strokes)),
    ),
    translator: GoogleTranslator(ioGet),
  );
}();

/// A aba Escrever: quadro, candidatos e a frase do livro (REC-01 a REC-15).
class WritingPage extends StatefulWidget {
  const WritingPage({
    super.key,
    required this.db,
    required this.settings,
    this.loadKit = loadBundledWritingKit,
    this.now = DateTime.now,
    this.openUrl = openExternalUrl,
    this.active = true,
  });

  final AppDatabase db;
  final WritingSettings settings;
  final WritingKitLoader loadKit;
  final DateTime Function() now;
  final UrlOpener openUrl;

  /// A tela está à vista (aba atual). Ao deixar de estar, a sessão de escrita termina (SYNC-02).
  final bool active;

  @override
  State<WritingPage> createState() => WritingPageState();
}

class WritingPageState extends State<WritingPage> {
  WritingKit? _kit;
  late WritingHistoryService _history;

  final _gate = RecognitionGate();
  final List<Stroke> _strokes = [];
  List<String> _candidates = const [];
  bool _offline = false;
  Size _boardSize = const Size(300, 300);

  String _sentence = '';

  /// Kanji gravado no histórico desde o último pedido de sincronização (SYNC-02).
  bool _wrote = false;
  VoidCallback? _onStudied;

  /// A frase montada até agora.
  String get sentence => _sentence;

  /// Põe [sentence] na linha da frase (Apagar, Limpar frase e as frases do histórico, FRASE-13).
  void loadSentence(String sentence) => setState(() => _sentence = sentence);

  @override
  void initState() {
    super.initState();
    widget.loadKit().then((kit) {
      if (!mounted) return;
      setState(() {
        _kit = kit;
        _history = WritingHistoryService(widget.db, kit.kanji);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onStudied = StudiedScope.of(context);
  }

  @override
  void didUpdateWidget(WritingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) _sessionEnded();
  }

  @override
  void dispose() {
    _sessionEnded();
    super.dispose();
  }

  /// SYNC-02: um pedido ao fim da sessão de escrita, se algo entrou no histórico.
  void _sessionEnded() {
    if (!_wrote) return;
    _wrote = false;
    _onStudied?.call();
  }

  void _addStroke(Stroke stroke) {
    setState(() => _strokes.add(stroke));
    _recognize();
  }

  /// REC-02, REC-10, REC-12: candidatos de todos os traços do quadro; só a resposta mais nova vale (REC-14).
  Future<void> _recognize() async {
    final ink = Ink(
      List.of(_strokes),
      width: _boardSize.width,
      height: _boardSize.height,
    );
    final result = await _gate.run(() => _kit!.recognizer.recognize(ink));
    if (result == null || !mounted) return;
    setState(() {
      _candidates = result.candidates;
      _offline = result.offline;
    });
  }

  /// REC-04, REC-05: tira o último traço; sem traços, o quadro fica vazio e sem candidatos.
  void _undo() {
    setState(() => _strokes.removeLast());
    if (_strokes.isEmpty) {
      _clearBoard();
    } else {
      _recognize();
    }
  }

  /// REC-05: quadro vazio e sem candidatos; pedidos em curso deixam de valer.
  void _clearBoard() {
    _gate.cancel();
    setState(() {
      _strokes.clear();
      _candidates = const [];
      _offline = false;
    });
  }

  /// REC-09: o candidato vai para o fim da frase e o quadro fica limpo; HIST-01: cada kanji
  /// dele entra no histórico.
  Future<void> _choose(String text) async {
    _clearBoard();
    setState(() => _sentence += text);
    await _history.recordCandidate(text, widget.now());
    _wrote = true;
    if (!mounted) return;
    await showKanjiInfo(
      context,
      text: text,
      kanji: _kit!.kanji,
      strokes: _kit!.strokes,
      settings: widget.settings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kit = _kit;
    // Ctrl+Z desfaz o último traço, como o botão "Desfazer traço" (REC-16).
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () {
          if (_strokes.isNotEmpty) _undo();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(l.writingTitle),
            actions: [
              // HIDE-01, HIDE-06: liga e desliga "Esconder traduções".
              ListenableBuilder(
                listenable: widget.settings,
                builder: (context, _) => IconButton(
                  isSelected: widget.settings.hideTranslations,
                  icon: const Icon(Icons.visibility_outlined),
                  selectedIcon: const Icon(Icons.visibility_off),
                  tooltip: l.writingHideTranslations,
                  onPressed: () => widget.settings.setHideTranslations(
                    !widget.settings.hideTranslations,
                  ),
                ),
              ),
              if (kit != null)
                IconButton(
                  icon: const Icon(Icons.history),
                  tooltip: l.writingHistory,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WritingHistoryPage(
                        db: widget.db,
                        kit: kit,
                        settings: widget.settings,
                        onLoadSentence: loadSentence,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: kit == null
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // FRASE-01: a frase fica acima do quadro; rola quando o palavra por palavra cresce.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(context).height * 0.4,
                          ),
                          child: SingleChildScrollView(
                            child: ListenableBuilder(
                              listenable: widget.settings,
                              builder: (context, _) => WritingSentence(
                                sentence: _sentence,
                                onChanged: loadSentence,
                                segmenter: kit.segmenter,
                                translator: kit.translator,
                                history: _history,
                                hide: widget.settings.hideTranslations,
                                now: widget.now,
                                openUrl: widget.openUrl,
                              ),
                            ),
                          ),
                        ),
                        _candidatesRow(context),
                        if (_offline)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              l.writingOfflineNotice,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  _boardSize = constraints.biggest;
                                  return WritingCanvas(
                                    strokes: List.of(_strokes),
                                    onStroke: _addStroke,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _strokes.isEmpty ? null : _undo,
                              icon: const Icon(Icons.undo),
                              label: Text(l.writingUndoStroke),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: _strokes.isEmpty ? null : _clearBoard,
                              icon: const Icon(Icons.clear),
                              label: Text(l.writingClear),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  /// Os candidatos, do mais para o menos parecido (REC-02).
  Widget _candidatesRow(BuildContext context) {
    final style = kanjiSerif().copyWith(fontSize: 26);
    return SizedBox(
      key: const ValueKey('writing-candidates'),
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final (i, c) in _candidates.indexed)
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
              child: OutlinedButton(
                key: ValueKey('candidate-$i'),
                onPressed: () => _choose(c),
                child: Text(c, style: style),
              ),
            ),
        ],
      ),
    );
  }
}
