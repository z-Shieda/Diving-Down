import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/domain/writing/word_dictionary.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// As palavras das lições embutidas (as 600 dos pacotes 1 e 2), como o app as tem.
Future<List<LessonWord>> lessonWords() async {
  final packs = [
    for (final name in ['pack_ja_v1.json', 'pack_ja_v2.json'])
      LessonPack.parse(await rootBundle.loadString('assets/lessons/$name')),
  ];
  return [for (final l in LessonPack.combine(packs).lessons) ...l.words];
}

/// O dicionário real: JMdict do asset somado às lições.
Future<WordDictionary> loadDictionary() async => WordDictionary.build(
      jmdictJson: await rootBundle.loadString('assets/writing/words_v1.json'),
      lessonWords: await lessonWords(),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FRASE-04 palavra das lições em português', () async {
    final dict = await loadDictionary();
    final words = await lessonWords();
    expect(words, hasLength(600));

    // 勉強 e 食べる estão nas lições e no JMdict: vale o português das lições.
    final study = dict.lookup('勉強')!;
    expect(study.meaning, 'estudo');
    expect(study.kana, 'べんきょう');
    expect(study.meaningIsEnglish, isFalse);
    expect(dict.lookup('食べる')!.meaning, 'comer');
    expect(dict.lookup('こんにちは')!.meaning, 'olá; boa tarde');
    // Toda palavra das lições sai com o português da própria lição (a primeira, se repetir).
    for (final w in words) {
      final entry = dict.lookup(w.writing)!;
      expect(entry.meaningIsEnglish, isFalse, reason: w.writing);
      expect(entry.meaning, words.firstWhere((x) => x.writing == w.writing).translation, reason: w.writing);
    }
  });

  test('FRASE-05 palavra do JMdict marcada inglês', () async {
    final dict = await loadDictionary();
    final lessons = {for (final w in await lessonWords()) w.writing};

    // 経済 e 大学生 não estão nas lições: significado do JMdict, marcado inglês.
    for (final writing in ['経済', '大学生']) {
      expect(lessons, isNot(contains(writing)));
    }
    final economy = dict.lookup('経済')!;
    expect(economy.kana, 'けいざい');
    expect(economy.meaning, startsWith('economy'));
    expect(economy.meaningIsEnglish, isTrue);
    expect(dict.lookup('大学生')!.meaningIsEnglish, isTrue);
    // Até 3 significados, separados por "; ".
    expect(dict.lookup('勉強')!.meaning, isNot(contains('study')));
    expect(economy.meaning.split('; ').length, inInclusiveRange(1, 3));
    // Fora do dicionário: nada.
    expect(dict.lookup('勉強す'), isNull);
    expect(dict.longestWriting, greaterThanOrEqualTo('こんにちは'.length));
  });

  test('FRASE-05 dicionário montado só com os dados dados', () {
    final dict = WordDictionary.build(
      jmdictJson: '{"palavras":[{"escrita":"猫","kana":"ねこ","significados":["cat","shamisen"]},'
          '{"escrita":"犬","kana":"いぬ","significados":["dog"]}]}',
      lessonWords: const [LessonWord(writing: '犬', kana: 'いぬ', translation: 'cachorro')],
    );

    expect(dict.lookup('猫')!.meaning, 'cat; shamisen');
    expect(dict.lookup('猫')!.meaningIsEnglish, isTrue);
    expect(dict.lookup('犬')!.meaning, 'cachorro');
    expect(dict.lookup('犬')!.meaningIsEnglish, isFalse);
    expect(dict.longestWriting, 1);
  });
}
