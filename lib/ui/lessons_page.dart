import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database.dart';
import '../domain/lessons/exercise_session.dart';
import '../domain/lessons/lesson_completion_service.dart';
import '../domain/lessons/lesson_repository.dart';
import '../l10n/app_localizations.dart';
import 'exercise_page.dart';
import 'lesson_page.dart';
import 'settings_page.dart';

/// Lê o pacote de lições. Os testes trocam por um pacote pequeno.
typedef LessonPackLoader = Future<LessonPack> Function();

/// O pacote embutido no app (LES-04: sem rede).
Future<LessonPack> loadBundledLessonPack() async =>
    LessonPack.parse(await rootBundle.loadString('assets/lessons/pack_ja_v1.json'));

/// Lista de lições: LES-01 a LES-03.
class LessonsPage extends StatefulWidget {
  const LessonsPage({
    super.key,
    required this.db,
    required this.reading,
    this.loadPack = loadBundledLessonPack,
    this.now = DateTime.now,
    this.random,
  });

  final AppDatabase db;
  final ReadingSettings reading;
  final LessonPackLoader loadPack;
  final DateTime Function() now;

  /// Ordem do exercício; os testes passam uma semente.
  final Random? random;

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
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

  /// Abre a apresentação da lição e, depois dela, o exercício (WORD-04).
  /// Ao voltar, a marca de concluída pode ter mudado (LES-03).
  Future<void> _open(LessonEntry entry) async {
    final lesson = await LessonRepository(widget.db, await _pack).load(entry.key);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    Future<void>? exercise;
    await navigator.push(MaterialPageRoute<void>(
      builder: (context) => LessonPage(
        lesson: lesson,
        reading: widget.reading,
        onStartExercise: () => exercise = navigator.pushReplacement(MaterialPageRoute<void>(
          builder: (context) => ExercisePage(
            lessonKey: entry.key,
            lesson: lesson,
            session: ExerciseSession(lesson.words, random: widget.random),
            completion: LessonCompletionService(widget.db, now: widget.now),
            reading: widget.reading,
          ),
        )),
      ),
    ));
    await exercise;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entries = _entries;
    return Scaffold(
      appBar: AppBar(title: Text(l.lessonsTitle)),
      body: entries == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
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
