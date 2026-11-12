import 'dart:convert';

import '../rule_error.dart';

/// Uma palavra da lição (WORD-01). Sem kanji, [writing] é igual a [kana].
class LessonWord {
  const LessonWord({
    required this.writing,
    required this.kana,
    required this.translation,
    this.example,
    this.exampleTranslation,
  });

  final String writing;
  final String kana;
  final String translation;
  final String? example;
  final String? exampleTranslation;
}

/// Uma lição: do pacote ou importada.
class Lesson {
  const Lesson({required this.title, required this.language, required this.words});

  final String title;
  final String language;
  final List<LessonWord> words;
}

/// Lê o arquivo de lição versão 1 do design.md (LFILE-02, LFILE-03).
///
/// Qualquer problema lança [RuleError.invalidImport] com o motivo.
class LessonFile {
  LessonFile._();

  static const formatVersion = 1;

  /// LFILE-05: só um objeto JSON com `"tipo": "licao"` é arquivo de lição;
  /// o resto segue para a importação de deck.
  static bool isLessonFile(String file) {
    try {
      final root = jsonDecode(file);
      return root is Map<String, Object?> && root['tipo'] == 'licao';
    } on FormatException {
      return false;
    }
  }

  static Lesson parse(String file) {
    final Object? root;
    try {
      root = jsonDecode(file);
    } on FormatException {
      throw _invalid(ImportReason.notJson, 'o arquivo não é JSON');
    }
    return fromJson(root);
  }

  /// Lê uma lição já decodificada (o arquivo importado ou uma lição do pacote).
  static Lesson fromJson(Object? root) {
    if (root is! Map<String, Object?>) throw _invalid(ImportReason.notObject, 'o arquivo não é um objeto JSON');
    if (root['tipo'] != 'licao') throw _invalid(ImportReason.lessonNotLesson, 'o arquivo não é uma lição');

    final version = root['versao_formato'];
    if (version != formatVersion) {
      throw _invalid(ImportReason.lessonUnknownVersion, 'versão de formato desconhecida: $version', '$version');
    }
    final title = root['titulo'];
    if (title is! String || title.trim().isEmpty) {
      throw _invalid(ImportReason.lessonMissingTitle, 'a lição não tem título');
    }
    final language = root['idioma'];
    if (language != 'ja') {
      throw _invalid(ImportReason.lessonUnknownLanguage, 'idioma desconhecido: $language', '$language');
    }
    final rawWords = root['palavras'];
    if (rawWords is! List || rawWords.isEmpty) {
      throw _invalid(ImportReason.lessonMissingWords, 'a lição não tem palavras');
    }

    final words = <LessonWord>[];
    for (var i = 0; i < rawWords.length; i++) {
      final n = '${i + 1}';
      final w = rawWords[i];
      if (w is! Map<String, Object?>) throw _invalid(ImportReason.lessonInvalidWord, 'palavra $n inválida', n);
      final writing = w['escrita'];
      final kana = w['kana'];
      final translation = w['traducao'];
      if (!_filled(writing) || !_filled(kana) || !_filled(translation)) {
        throw _invalid(ImportReason.lessonWordFieldsEmpty, 'palavra $n sem escrita, kana ou tradução', n);
      }
      final example = w['exemplo'];
      final exampleTranslation = w['exemplo_traducao'];
      if ((example != null && example is! String) || (exampleTranslation != null && exampleTranslation is! String)) {
        throw _invalid(ImportReason.lessonInvalidWord, 'palavra $n inválida', n);
      }
      words.add(LessonWord(
        writing: writing as String,
        kana: kana as String,
        translation: translation as String,
        example: example as String?,
        exampleTranslation: exampleTranslation as String?,
      ));
    }
    return Lesson(title: title, language: 'ja', words: words);
  }

  static bool _filled(Object? value) => value is String && value.trim().isNotEmpty;

  static RuleError _invalid(ImportReason reason, String text, [String? detail]) =>
      RuleError.invalidImport(reason, text, detail: detail);
}
