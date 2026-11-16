import 'package:flutter/material.dart';

import '../domain/lessons/lesson_file.dart';
import '../domain/lessons/romaji.dart';
import '../l10n/app_localizations.dart';
import 'listen_buttons.dart';
import 'settings_page.dart';

/// Apresentação das palavras, uma por vez: WORD-01 a WORD-04, READ-01 a READ-03.
class LessonPage extends StatefulWidget {
  const LessonPage({super.key, required this.lesson, required this.reading, required this.onStartExercise});

  final Lesson lesson;
  final ReadingSettings reading;

  /// WORD-04: "Próxima" na última palavra.
  final VoidCallback onStartExercise;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int _index = 0;

  /// READ-03: a leitura escondida aparece depois de tocar na palavra.
  bool _revealed = false;

  void _next() {
    if (_index == widget.lesson.words.length - 1) {
      widget.onStartExercise();
      return;
    }
    setState(() {
      _index++;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final word = widget.lesson.words[_index];
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: ListenableBuilder(
        listenable: widget.reading,
        builder: (context, _) {
          final reading = widget.reading;
          // WORD-02: sem kanji, a escrita já é o kana.
          final hasKanaLine = word.writing != word.kana;
          final showKana = reading.showKana || _revealed;
          final showRomaji = reading.romajiVisible || _revealed;
          final hidden = (hasKanaLine && !showKana) || !showRomaji;
          final example = word.example;
          final exampleTranslation = word.exampleTranslation;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(l.lessonProgress(_index + 1, widget.lesson.words.length),
                  style: text.labelLarge, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              InkWell(
                key: const ValueKey('lesson-word'),
                onTap: hidden ? () => setState(() => _revealed = true) : null,
                child: Column(
                  children: [
                    Text(word.writing, style: text.displayMedium, textAlign: TextAlign.center),
                    if (hasKanaLine && showKana) Text(word.kana, style: text.titleLarge, textAlign: TextAlign.center),
                    if (showRomaji)
                      Text(Romaji.fromKana(word.kana), style: text.titleMedium, textAlign: TextAlign.center),
                    if (hidden)
                      Text(l.lessonTapToReveal, style: text.bodySmall, textAlign: TextAlign.center),
                  ],
                ),
              ),
              // VOZ-16: ouvir o kana da palavra mostrada.
              Center(child: ListenButtons(key: ValueKey(_index), text: word.kana)),
              const SizedBox(height: 16),
              Text(word.translation, style: text.headlineSmall, textAlign: TextAlign.center),
              if (example != null) ...[
                const SizedBox(height: 24),
                Text(example, style: text.titleMedium, textAlign: TextAlign.center),
                if (exampleTranslation != null)
                  Text(exampleTranslation, style: text.bodyLarge, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 32),
              FilledButton(onPressed: _next, child: Text(l.lessonNext)),
            ],
          );
        },
      ),
    );
  }
}
