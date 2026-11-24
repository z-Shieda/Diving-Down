import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/typing/reading_answers.dart';
import 'package:flutter_test/flutter_test.dart';

const nichi = KanjiEntry(
  kanji: '日',
  frequency: 1,
  meaning: 'dia, sol',
  on: ['ニチ', 'ジツ'],
  kun: ['ひ', '-び', '-か'],
  example: KanjiExample(writing: '今日', kana: 'きょう', translation: 'hoje'),
);

const taberu = KanjiEntry(
  kanji: '食',
  frequency: 2,
  meaning: 'comer',
  on: ['ショク'],
  kun: ['た.べる', 'く.う', 'く.らう'],
  example: KanjiExample(writing: '食事', kana: 'しょくじ', translation: 'refeição'),
);

void main() {
  test('T02 leitura dividida nos separadores do Anki', () {
    expect(ReadingAnswers.forCard(reading: 'にち、じつ'), ['にち', 'じつ']);
    expect(ReadingAnswers.forCard(reading: 'きょう。こんにち'), ['きょう', 'こんにち']);
    expect(ReadingAnswers.forCard(reading: 'ひと・にん'), ['ひと', 'にん']);
    expect(ReadingAnswers.forCard(reading: 'a, いぬ / ねこ; とり  うま'), ['いぬ', 'ねこ', 'とり', 'うま']);
    expect(ReadingAnswers.forCard(reading: 'きょう'), ['きょう']);
  });

  test('T02 ponto e hífen saem da leitura', () {
    expect(ReadingAnswers.forCard(reading: 'た.べる'), ['たべる']);
    expect(ReadingAnswers.forCard(reading: '-ほん'), ['ほん']);
  });

  test('T02 romaji e leitura vazia não dão resposta', () {
    expect(ReadingAnswers.forCard(reading: 'kyou'), isEmpty);
    expect(ReadingAnswers.forCard(reading: 'きょう、kyou'), ['きょう']);
    expect(ReadingAnswers.forCard(reading: ''), isEmpty);
    expect(ReadingAnswers.forCard(reading: '   '), isEmpty);
    expect(ReadingAnswers.forCard(reading: null), isEmpty);
  });

  test('T02 leitura em katakana vira hiragana e não repete', () {
    expect(ReadingAnswers.forCard(reading: 'コーヒー'), ['こーひー']);
    expect(ReadingAnswers.forCard(reading: 'きょう、キョウ'), ['きょう']);
  });

  test('T02 kanji do catálogo usa on em hiragana e kun', () {
    expect(ReadingAnswers.forCard(reading: null, kanji: nichi), ['にち', 'じつ', 'ひ', 'び', 'か']);
    expect(ReadingAnswers.forCard(reading: 'ignorada', kanji: taberu), ['しょく', 'たべる', 'くう', 'くらう']);
  });

  test('T02 confere romaji e kana com as leituras', () {
    expect(ReadingAnswers.matches('kyou', ['きょう']), isTrue);
    expect(ReadingAnswers.matches('きょう', ['きょう']), isTrue);
    expect(ReadingAnswers.matches('jitsu', ['にち', 'じつ']), isTrue);
    expect(ReadingAnswers.matches('kyou', ['きのう']), isFalse);
    expect(ReadingAnswers.matches('', ['きょう']), isFalse);
  });

  test('T02 espaços e n final não atrapalham', () {
    expect(ReadingAnswers.matches(' kyo u ', ['きょう']), isTrue);
    expect(ReadingAnswers.matches('きょ　う', ['きょう']), isTrue);
    expect(ReadingAnswers.matches('nihon', ['にほん']), isTrue);
    expect(ReadingAnswers.matches('にほn', ['にほん']), isTrue);
  });

  test('T02 frente com kanji', () {
    expect(ReadingAnswers.hasKanji('今日'), isTrue);
    expect(ReadingAnswers.hasKanji('お茶'), isTrue);
    expect(ReadingAnswers.hasKanji('ねこ'), isFalse);
    expect(ReadingAnswers.hasKanji('コーヒー'), isFalse);
    expect(ReadingAnswers.hasKanji('inu'), isFalse);
  });

  test('DIG-27 katakana igual a hiragana', () {
    expect(ReadingAnswers.matches('キョウ', ['きょう']), isTrue);
    final katakanaReading = ReadingAnswers.forCard(reading: 'キョウ');
    expect(ReadingAnswers.matches('きょう', katakanaReading), isTrue);
    expect(ReadingAnswers.matches('kyou', katakanaReading), isTrue);
    expect(ReadingAnswers.matches('キヨウ', ['きょう']), isFalse);
  });

  test('DIG-28 vogal longa faltando é erro', () {
    expect(ReadingAnswers.matches('kyo', ['きょう']), isFalse);
    expect(ReadingAnswers.matches('toukyo', ['とうきょう']), isFalse);
    expect(ReadingAnswers.matches('tokyo', ['とうきょう']), isFalse);
    expect(ReadingAnswers.matches('toukyou', ['とうきょう']), isTrue);
  });
}
