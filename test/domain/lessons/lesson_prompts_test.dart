import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_prompts.dart';
import 'package:flutter_test/flutter_test.dart';

/// O bloco ```json do prompt.
String jsonBlock(String prompt) {
  final match = RegExp(r'```json\n(.*?)\n```', dotAll: true).firstMatch(prompt);
  expect(match, isNotNull, reason: 'o prompt precisa do formato do arquivo');
  return match!.group(1)!;
}

void main() {
  test('GEN-03 prompts têm regras e formato', () {
    for (final kind in LessonPromptKind.values) {
      final prompt = LessonPrompts.forKind(kind);
      final reason = kind.name;

      // O formato exato: o exemplo é um arquivo de lição válido.
      final lesson = LessonFile.parse(jsonBlock(prompt));
      expect(lesson.words, hasLength(2), reason: reason);
      expect(lesson.words[1].writing, lesson.words[1].kana, reason: reason);
      expect(jsonBlock(prompt), LessonPrompts.exampleFile, reason: reason);
      for (final field in ['"tipo": "licao"', '"versao_formato": ${LessonFile.formatVersion}', '"idioma": "ja"']) {
        expect(prompt, contains(field), reason: reason);
      }

      // As regras da lição.
      expect(prompt, contains('Cerca de 10 palavras'), reason: reason);
      expect(prompt, contains('"escrita", "kana" e "traducao" são obrigatórios'), reason: reason);
      expect(prompt, contains('Sem kanji, repita o kana'), reason: reason);
      expect(prompt, contains('português'), reason: reason);

      // Pede um arquivo para baixar.
      expect(prompt, contains('Entregue o resultado como um arquivo .json para eu baixar'), reason: reason);
    }

    expect(LessonPrompts.forKind(LessonPromptKind.pdf), contains('a partir do PDF que vou anexar'));
    expect(LessonPrompts.forKind(LessonPromptKind.theme), contains('sobre um tema'));
    // Os três prompts são diferentes.
    expect({for (final k in LessonPromptKind.values) LessonPrompts.forKind(k)}, hasLength(3));
  });

  test('GEN-06 prompt de progresso prioriza erros', () {
    final prompt = LessonPrompts.forKind(LessonPromptKind.progress);

    expect(prompt, contains('Vou anexar o arquivo exportado do app'));
    expect(prompt, contains('Priorize as palavras com mais erros (mais respostas "errei")'));
    // Os outros prompts não pedem isso.
    expect(LessonPrompts.forKind(LessonPromptKind.pdf), isNot(contains('mais erros')));
    expect(LessonPrompts.forKind(LessonPromptKind.theme), isNot(contains('mais erros')));
  });
}
