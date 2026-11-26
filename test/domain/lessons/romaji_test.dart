import 'package:diving_down/domain/lessons/romaji.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('READ-05 romaji no estilo de digitação', () {
    // Exemplos da spec e da tarefa T01; o resto vem da regra do design.md.
    expect(Romaji.fromKana('とうきょう'), 'toukyou');
    expect(Romaji.fromKana('きって'), 'kitte');
    expect(Romaji.fromKana('せんせい'), 'sensei');
    expect(Romaji.fromKana('きょう'), 'kyou');
    expect(Romaji.fromKana('じゃあ'), 'jaa');
    expect(Romaji.fromKana('コーヒー'), 'koohii');
    expect(Romaji.fromKana('ちょっと'), 'chotto');
    expect(Romaji.fromKana('しゃしん'), 'shashin');
    expect(Romaji.fromKana('つくえ'), 'tsukue');
    // ん antes de な行 leva apóstrofo, como se digita (decisão da usuária,
    // "kon'nichiha (Recomendado)"); antes de outra consoante fica "n".
    expect(Romaji.fromKana('こんにちは'), "kon'nichiha");
    expect(Romaji.fromKana('どんな'), "don'na");
    expect(Romaji.fromKana('こんな'), "kon'na");
    expect(Romaji.fromKana('そんな'), "son'na");
    expect(Romaji.fromKana('あんない'), "an'nai");
    expect(Romaji.fromKana('さんぽ'), 'sanpo');
  });

  test('READ-05 ん vira n apóstrofo antes de vogal, de y e de な行', () {
    expect(Romaji.fromKana('みんな'), "min'na");
    expect(Romaji.fromKana('おんねん'), "on'nen");
    expect(Romaji.fromKana('こんぬ'), "kon'nu");
    expect(Romaji.fromKana('ほんの'), "hon'no");
    expect(Romaji.fromKana('ナンニ'), "nan'ni");
    expect(Romaji.fromKana('ほんや'), "hon'ya");
    expect(Romaji.fromKana('きんえん'), "kin'en");
    expect(Romaji.fromKana('ぜんいん'), "zen'in");
    expect(Romaji.fromKana('こんやく'), "kon'yaku");
    expect(Romaji.fromKana('しんぶん'), 'shinbun');
    expect(Romaji.fromKana('ほん'), 'hon');
  });

  test('READ-05 kana com escrita de teclado: づ, ぢ, を, ふ, ち', () {
    expect(Romaji.fromKana('つづく'), 'tsuduku');
    expect(Romaji.fromKana('はなぢ'), 'hanadi');
    expect(Romaji.fromKana('ほんを'), 'honwo');
    expect(Romaji.fromKana('ふじさん'), 'fujisan');
    expect(Romaji.fromKana('ちず'), 'chizu');
    expect(Romaji.fromKana('ぎゅうにゅう'), 'gyuunyuu');
    expect(Romaji.fromKana('ひゃく'), 'hyaku');
  });

  test('READ-05 っ dobra a primeira letra da sílaba seguinte', () {
    expect(Romaji.fromKana('まっちゃ'), 'maccha');
    expect(Romaji.fromKana('ざっし'), 'zasshi');
    expect(Romaji.fromKana('いっぱい'), 'ippai');
    expect(Romaji.fromKana('みっつ'), 'mittsu');
    // Sem consoante depois, っ fica como se digita sozinho.
    expect(Romaji.fromKana('あっ'), 'axtsu');
  });

  test('READ-05 katakana com ー e sons estrangeiros', () {
    expect(Romaji.fromKana('ラーメン'), 'raamen');
    expect(Romaji.fromKana('ビール'), 'biiru');
    expect(Romaji.fromKana('パーティー'), 'paathii');
    expect(Romaji.fromKana('ファイル'), 'fairu');
    expect(Romaji.fromKana('チェック'), 'chekku');
    expect(Romaji.fromKana('ウェブ'), 'webu');
    expect(Romaji.fromKana('ヴァイオリン'), 'vaiorin');
    expect(Romaji.fromKana('ディスク'), 'dhisuku');
  });

  test('READ-05 hiragana e katakana juntos e caracteres que não são kana', () {
    expect(Romaji.fromKana('テレビをみる'), 'terebiwomiru');
    // Kanji e letras passam sem mudança.
    expect(Romaji.fromKana('日本'), '日本');
    expect(Romaji.fromKana('Tシャツ'), 'Tshatsu');
    expect(Romaji.fromKana(''), '');
  });

  test('VOZ-06 katakana vira hiragana para as leituras on', () {
    expect(Romaji.toHiragana('ニチ'), 'にち');
    expect(Romaji.toHiragana('ジツ'), 'じつ');
    expect(Romaji.toHiragana('ひ'), 'ひ');
    expect(Romaji.toHiragana('ー'), 'ー');
  });
}
