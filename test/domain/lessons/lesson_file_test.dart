import 'dart:convert';

import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:flutter_test/flutter_test.dart';

/// Arquivo de lição válido, no formato versão 1 do design.md.
Map<String, Object?> validLesson() => {
      'tipo': 'licao',
      'versao_formato': 1,
      'titulo': 'Lição 1 - Cumprimentos',
      'idioma': 'ja',
      'palavras': [
        {
          'escrita': '今日',
          'kana': 'きょう',
          'traducao': 'hoje',
          'exemplo': '今日は暑いです。',
          'exemplo_traducao': 'Hoje está quente.',
        },
        {'escrita': 'ありがとう', 'kana': 'ありがとう', 'traducao': 'obrigado'},
        {'escrita': '水', 'kana': 'みず', 'traducao': 'água'},
      ],
    };

String encode(Map<String, Object?> file) => jsonEncode(file);

/// [file] com a palavra [index] (base 0) trocada por [word].
String withWord(int index, Object? word) {
  final file = validLesson();
  final words = List<Object?>.of(file['palavras'] as List<Object?>);
  words[index] = word;
  file['palavras'] = words;
  return encode(file);
}

Matcher refused(ImportReason reason, String text, [String? detail]) => throwsA(isA<RuleError>()
    .having((e) => e.code, 'code', RuleCode.invalidImport)
    .having((e) => e.importReason, 'importReason', reason)
    .having((e) => e.reason, 'reason', text)
    .having((e) => e.detail, 'detail', detail));

void main() {
  test('LFILE-02 leitura aceita lição válida com e sem exemplo', () {
    final lesson = LessonFile.parse(encode(validLesson()));

    expect(lesson.title, 'Lição 1 - Cumprimentos');
    expect(lesson.language, 'ja');
    expect(
      lesson.words.map((w) => (w.writing, w.kana, w.translation, w.example, w.exampleTranslation)),
      [
        ('今日', 'きょう', 'hoje', '今日は暑いです。', 'Hoje está quente.'),
        ('ありがとう', 'ありがとう', 'obrigado', null, null),
        ('水', 'みず', 'água', null, null),
      ],
    );
  });

  test('LFILE-02 leitura recusa o que não é JSON nem objeto', () {
    expect(() => LessonFile.parse('{"tipo": "licao",'),
        refused(ImportReason.notJson, 'o arquivo não é JSON'));
    expect(() => LessonFile.parse('[1, 2]'),
        refused(ImportReason.notObject, 'o arquivo não é um objeto JSON'));
  });

  test('LFILE-02 leitura recusa tipo diferente de licao', () {
    final deck = validLesson()..remove('tipo');
    expect(() => LessonFile.parse(encode(deck)),
        refused(ImportReason.lessonNotLesson, 'o arquivo não é uma lição'));
    expect(() => LessonFile.parse(encode(validLesson()..['tipo'] = 'deck')),
        refused(ImportReason.lessonNotLesson, 'o arquivo não é uma lição'));
  });

  test('LFILE-02 leitura recusa versão diferente de 1', () {
    expect(() => LessonFile.parse(encode(validLesson()..['versao_formato'] = 2)),
        refused(ImportReason.lessonUnknownVersion, 'versão de formato desconhecida: 2', '2'));
    expect(() => LessonFile.parse(encode(validLesson()..remove('versao_formato'))),
        refused(ImportReason.lessonUnknownVersion, 'versão de formato desconhecida: null', 'null'));
  });

  test('LFILE-02 leitura recusa título vazio', () {
    for (final title in ['', '   ', null, 7]) {
      expect(() => LessonFile.parse(encode(validLesson()..['titulo'] = title)),
          refused(ImportReason.lessonMissingTitle, 'a lição não tem título'));
    }
  });

  test('LFILE-02 leitura recusa idioma diferente de ja', () {
    expect(() => LessonFile.parse(encode(validLesson()..['idioma'] = 'en')),
        refused(ImportReason.lessonUnknownLanguage, 'idioma desconhecido: en', 'en'));
    expect(() => LessonFile.parse(encode(validLesson()..remove('idioma'))),
        refused(ImportReason.lessonUnknownLanguage, 'idioma desconhecido: null', 'null'));
  });

  test('LFILE-02 leitura recusa lista de palavras vazia ou ausente', () {
    expect(() => LessonFile.parse(encode(validLesson()..['palavras'] = <Object?>[])),
        refused(ImportReason.lessonMissingWords, 'a lição não tem palavras'));
    expect(() => LessonFile.parse(encode(validLesson()..remove('palavras'))),
        refused(ImportReason.lessonMissingWords, 'a lição não tem palavras'));
    expect(() => LessonFile.parse(encode(validLesson()..['palavras'] = 'hoje')),
        refused(ImportReason.lessonMissingWords, 'a lição não tem palavras'));
  });

  test('LFILE-03 leitura recusa palavra sem tradução', () {
    expect(
      () => LessonFile.parse(withWord(1, {'escrita': 'ありがとう', 'kana': 'ありがとう'})),
      refused(ImportReason.lessonWordFieldsEmpty, 'palavra 2 sem escrita, kana ou tradução', '2'),
    );
  });

  test('LFILE-03 leitura recusa palavra sem escrita ou kana, ou com campo em branco', () {
    final cases = <Map<String, Object?>>[
      {'kana': 'みず', 'traducao': 'água'},
      {'escrita': '水', 'traducao': 'água'},
      {'escrita': '  ', 'kana': 'みず', 'traducao': 'água'},
      {'escrita': '水', 'kana': '', 'traducao': 'água'},
      {'escrita': '水', 'kana': 'みず', 'traducao': ' '},
      {'escrita': '水', 'kana': 3, 'traducao': 'água'},
    ];
    for (final word in cases) {
      expect(() => LessonFile.parse(withWord(2, word)),
          refused(ImportReason.lessonWordFieldsEmpty, 'palavra 3 sem escrita, kana ou tradução', '3'),
          reason: '$word');
    }
  });

  test('LFILE-03 leitura recusa palavra que não é objeto ou com exemplo inválido', () {
    expect(() => LessonFile.parse(withWord(0, 'hoje')),
        refused(ImportReason.lessonInvalidWord, 'palavra 1 inválida', '1'));
    expect(
      () => LessonFile.parse(withWord(1, {'escrita': '水', 'kana': 'みず', 'traducao': 'água', 'exemplo': 5})),
      refused(ImportReason.lessonInvalidWord, 'palavra 2 inválida', '2'),
    );
    expect(
      () => LessonFile.parse(
          withWord(1, {'escrita': '水', 'kana': 'みず', 'traducao': 'água', 'exemplo_traducao': true})),
      refused(ImportReason.lessonInvalidWord, 'palavra 2 inválida', '2'),
    );
  });

  test('LFILE-05 só objeto JSON com tipo licao é arquivo de lição', () {
    expect(LessonFile.isLessonFile(jsonEncode({'tipo': 'licao'})), isTrue);
    expect(LessonFile.isLessonFile(jsonEncode({'tipo': 'licao', 'versao_formato': 9})), isTrue);
    expect(LessonFile.isLessonFile(jsonEncode({'versao_formato': 1, 'deck': {'nome': 'x'}})), isFalse);
    expect(LessonFile.isLessonFile(jsonEncode({'tipo': 'deck'})), isFalse);
    expect(LessonFile.isLessonFile(jsonEncode(['licao'])), isFalse);
    expect(LessonFile.isLessonFile('isto não é json {'), isFalse);
  });
}
