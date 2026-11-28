import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/database.dart';
import '../data/last_lesson_store.dart';
import '../domain/lessons/exercise_session.dart';
import '../domain/lessons/lesson_completion_service.dart';
import '../domain/lessons/lesson_prompts.dart';
import '../domain/lessons/lesson_repository.dart';
import '../l10n/app_localizations.dart';
import 'data_revision.dart';
import 'exercise_page.dart';
import 'lesson_page.dart';
import 'settings_page.dart';

/// Lê o pacote de lições. Os testes trocam por um pacote pequeno.
typedef LessonPackLoader = Future<LessonPack> Function();

/// Texto de um asset embutido. Lê os bytes e decodifica aqui, sem o cache e o
/// isolate de `loadString`, que travam a leitura repetida nos testes de tela.
Future<String> loadAssetText(String path) async {
  final data = await rootBundle.load(path);
  return utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
}

/// Os pacotes embutidos no app (LES-04: sem rede): lições 1 a 30 e 31 a 60 (PACK2-01).
Future<LessonPack> loadBundledLessonPack() async => LessonPack.combine([
      LessonPack.parse(await loadAssetText('assets/lessons/pack_ja_v1.json')),
      LessonPack.parse(await loadAssetText('assets/lessons/pack_ja_v2.json')),
    ]);

/// Abre um link fora do app; `false` quando não abriu. Os testes trocam.
typedef UrlOpener = Future<bool> Function(Uri url);

/// Abre [url] no navegador ou no app que o sistema escolher (GEN-02).
Future<bool> openExternalUrl(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

/// O Claude, onde o usuário cola o prompt (GEN-02).
final claudeUrl = Uri.parse('https://claude.ai/new');

/// Abre a apresentação da lição [lessonKey] e, depois dela, o exercício
/// (WORD-04). Entrar na lição a grava como a última aberta (LOBBY-31).
/// Termina quando o usuário volta da lição ou do exercício.
Future<void> openLesson(
  BuildContext context, {
  required AppDatabase db,
  required LessonPack pack,
  required String lessonKey,
  required ReadingSettings reading,
  required LastLessonStore lastLesson,
  DateTime Function() now = DateTime.now,
  Random? random,
}) async {
  final navigator = Navigator.of(context);
  final lesson = await LessonRepository(db, pack).load(lessonKey);
  await lastLesson.remember(lessonKey);
  if (!navigator.mounted) return;
  Future<void>? exercise;
  await navigator.push(MaterialPageRoute<void>(
    builder: (context) => LessonPage(
      lesson: lesson,
      reading: reading,
      onStartExercise: () => exercise = navigator.pushReplacement(MaterialPageRoute<void>(
        builder: (context) => ExercisePage(
          lessonKey: lessonKey,
          lesson: lesson,
          session: ExerciseSession(lesson.words, random: random),
          completion: LessonCompletionService(db, now: now),
          reading: reading,
        ),
      )),
    ),
  ));
  await exercise;
}

/// Lista de lições: LES-01 a LES-03. Gerar lição com o Claude: GEN-01, GEN-02, GEN-04, GEN-05.
class LessonsPage extends StatefulWidget {
  const LessonsPage({
    super.key,
    required this.db,
    required this.reading,
    this.loadPack = loadBundledLessonPack,
    this.now = DateTime.now,
    this.random,
    required this.lastLesson,
    this.openUrl = openExternalUrl,
  });

  final AppDatabase db;
  final ReadingSettings reading;
  final LessonPackLoader loadPack;

  /// Onde fica a última lição aberta, para o "Continuar" (LOBBY-31).
  final LastLessonStore lastLesson;
  final DateTime Function() now;

  /// Ordem do exercício; os testes passam uma semente.
  final Random? random;
  final UrlOpener openUrl;

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> with ReloadOnSync {
  @override
  void reloadData() => _reload();

  late final Future<LessonPack> _pack = widget.loadPack();
  List<LessonEntry>? _entries;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final entries = await LessonRepository(widget.db, await _pack).list();
    if (mounted) setState(() => _entries = entries);
  }

  /// Ao voltar, a marca de concluída pode ter mudado (LES-03).
  Future<void> _open(LessonEntry entry) async {
    final pack = await _pack;
    if (!mounted) return;
    await openLesson(
      context,
      db: widget.db,
      pack: pack,
      lessonKey: entry.key,
      reading: widget.reading,
      lastLesson: widget.lastLesson,
      now: widget.now,
      random: widget.random,
    );
    await _reload();
  }

  /// GEN-01: as três opções.
  Future<void> _generate() async {
    final l = AppLocalizations.of(context);
    final kind = await showModalBottomSheet<LessonPromptKind>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (kind, label, icon) in [
              (LessonPromptKind.pdf, l.generateFromPdf, Icons.picture_as_pdf),
              (LessonPromptKind.theme, l.generateFromTheme, Icons.lightbulb),
              (LessonPromptKind.progress, l.generateFromProgress, Icons.insights),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.of(context).pop(kind),
              ),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;
    await _sendToClaude(kind);
  }

  /// GEN-02: copia o prompt e abre o Claude. GEN-04/GEN-05: avisa o resultado;
  /// o prompt fica copiado mesmo quando o Claude não abre.
  Future<void> _sendToClaude(LessonPromptKind kind) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: LessonPrompts.forKind(kind)));
    // O aviso aparece antes de o Claude abrir: depois, o app já está ao fundo.
    messenger.showSnackBar(SnackBar(content: Text(l.generatePromptCopied)));
    await WidgetsBinding.instance.endOfFrame;
    final opened = await widget.openUrl(claudeUrl);
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.generateClaudeFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entries = _entries;
    return Scaffold(
      appBar: AppBar(title: Text(l.lessonsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generate,
        icon: const Icon(Icons.auto_awesome),
        label: Text(l.generateLesson),
      ),
      body: entries == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              // LES-05: o botão "Gerar lição com Claude" não cobre a última lição. Um
              // padding explícito tira o da barra do sistema, que o botão respeita.
              padding: EdgeInsets.only(bottom: 88 + MediaQuery.paddingOf(context).bottom),
              children: [
                for (final entry in entries)
                  ListTile(
                    key: ValueKey(entry.key),
                    title: Text(entry.title),
                    subtitle: Text(l.lessonWordCount(entry.wordCount)),
                    trailing: entry.completed
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l.lessonCompleted),
                              const SizedBox(width: 8),
                              const Icon(Icons.check_circle),
                            ],
                          )
                        : null,
                    onTap: () => _open(entry),
                  ),
              ],
            ),
    );
  }
}
