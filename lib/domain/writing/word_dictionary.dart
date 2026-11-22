import 'dart:convert';
import 'dart:math';

import '../lessons/lesson_file.dart';

/// Uma palavra do palavra por palavra: escrita, kana e significado.
class WordEntry {
  const WordEntry({required this.writing, required this.kana, required this.meaning, required this.meaningIsEnglish});

  final String writing;
  final String kana;

  /// O português das lições (FRASE-04) ou os significados do JMdict separados por "; " (FRASE-05).
  final String meaning;

  /// Verdadeiro quando o significado é o inglês do JMdict: a tela mostra a marca "(inglês)" (FRASE-05).
  final bool meaningIsEnglish;
}

/// As palavras das lições do app, em português, somadas às do JMdict (`assets/writing/words_v1.json`);
/// a das lições vale primeiro quando as duas têm a mesma escrita (FRASE-04).
class WordDictionary {
  WordDictionary._(this._byWriting) : longestWriting = _byWriting.keys.fold(0, (m, w) => max(m, w.length));

  final Map<String, WordEntry> _byWriting;

  /// O comprimento (em unidades de código) da maior escrita, para a busca da maior palavra.
  final int longestWriting;

  static WordDictionary build({required String jmdictJson, required Iterable<LessonWord> lessonWords}) {
    final byWriting = <String, WordEntry>{};
    for (final w in lessonWords) {
      byWriting.putIfAbsent(
          w.writing, () => WordEntry(writing: w.writing, kana: w.kana, meaning: w.translation, meaningIsEnglish: false));
    }
    final root = jsonDecode(jmdictJson) as Map<String, Object?>;
    for (final w in (root['palavras'] as List<Object?>).cast<Map<String, Object?>>()) {
      final writing = w['escrita'] as String;
      byWriting.putIfAbsent(
        writing,
        () => WordEntry(
          writing: writing,
          kana: w['kana'] as String,
          meaning: (w['significados'] as List<Object?>).cast<String>().join('; '),
          meaningIsEnglish: true,
        ),
      );
    }
    return WordDictionary._(byWriting);
  }

  /// A palavra escrita exatamente como [writing]; nula quando não há.
  WordEntry? lookup(String writing) => _byWriting[writing];
}
