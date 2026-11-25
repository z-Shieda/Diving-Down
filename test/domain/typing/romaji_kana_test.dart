import 'package:diving_down/domain/typing/reading_answers.dart';
import 'package:diving_down/domain/typing/romaji_kana.dart';
import 'package:flutter_test/flutter_test.dart';

void expectConverts(Map<String, String> cases) {
  for (final MapEntry(key: typed, value: kana) in cases.entries) {
    expect(RomajiKana.convert(typed), kana, reason: typed);
  }
}

void main() {
  test('T01 sílabas simples e compostas viram hiragana', () {
    expectConverts({
      'ka': 'か',
      'kya': 'きゃ',
      'kyou': 'きょう',
      'nya': 'にゃ',
      'aiueo': 'あいうえお',
      'taberu': 'たべる',
    });
  });

  test('T01 Hepburn e Kunrei dão o mesmo kana', () {
    expectConverts({
      'shi': 'し',
      'si': 'し',
      'chi': 'ち',
      'ti': 'ち',
      'tsu': 'つ',
      'tu': 'つ',
      'fu': 'ふ',
      'hu': 'ふ',
      'ji': 'じ',
      'zi': 'じ',
      'sha': 'しゃ',
      'sya': 'しゃ',
    });
  });

  test('T01 consoante dobrada vira っ', () {
    expectConverts({'kka': 'っか', 'kitte': 'きって', 'zasshi': 'ざっし'});
  });

  test('T01 tch do Hepburn vira っ', () {
    expectConverts({'kotchi': 'こっち', 'matcha': 'まっちゃ', 'itchi': 'いっち'});
    expect(ReadingAnswers.matches('kotchi', ['こっち']), isTrue);
  });

  test('T01 ん com nn, apóstrofo e n antes de consoante', () {
    expectConverts({
      'nn': 'ん',
      "n'a": 'んあ',
      "kon'nichiha": 'こんにちは',
      'nka': 'んか',
      'nya': 'にゃ',
      'na': 'な',
      'sensei': 'せんせい',
    });
  });

  test('T01 hífen vira ー e x ou l fazem kana pequeno', () {
    expectConverts({
      '-': 'ー',
      'ra-mennn': 'らーめんn',
      'su-pa-': 'すーぱー',
      'xa': 'ぁ',
      'la': 'ぁ',
      'xtsu': 'っ',
      'ltu': 'っ',
      'xyo': 'ょ',
    });
  });

  test('T01 maiúsculas valem como minúsculas', () {
    expectConverts({'KA': 'か', 'Kyou': 'きょう', 'SHI': 'し'});
  });

  test('T01 o que não forma sílaba fica como digitado', () {
    expectConverts({'k': 'k', 'ky': 'ky', 'kan': 'かn', 'n': 'n', 'sh': 'sh', 'kyoun': 'きょうn'});
  });

  test('T01 kana já escrito passa igual', () {
    expectConverts({'きょう': 'きょう', 'キョウ': 'キョウ', 'きょu': 'きょう', 'にほん': 'にほん'});
  });

  test('DIG-08 n final vira ん', () {
    expect(RomajiKana.finish('kan'), 'かん');
    expect(RomajiKana.finish('nihon'), 'にほん');
    expect(RomajiKana.finish('n'), 'ん');
    // No meio, o n antes de vogal continua sendo な行.
    expect(RomajiKana.finish('kana'), 'かな');
    expect(RomajiKana.finish('kann'), 'かん');
    // O n antes de espaço também vira ん, no campo e ao conferir.
    expect(RomajiKana.convert('hon '), 'ほん ');
    expect(ReadingAnswers.matches('hon ', ['ほん']), isTrue);
    expect(ReadingAnswers.matches('kan ji', ['かんじ']), isTrue);
  });
}
