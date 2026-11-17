import 'package:diving_down/domain/speech/pronunciation_score.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FALA-09 normaliza o texto antes de comparar', () {
    // Katakana vira hiragana.
    expect(PronunciationScore.normalize('センセイ'), 'せんせい');
    // Katakana de meia largura, com ﾞ e ﾟ juntando com o kana anterior.
    expect(PronunciationScore.normalize('ｾﾝｾｲ'), 'せんせい');
    expect(PronunciationScore.normalize('ｶﾞｯｺｳ'), 'がっこう');
    expect(PronunciationScore.normalize('ﾊﾟﾝ'), 'ぱん');
    // Sem espaços e pontuação.
    expect(PronunciationScore.normalize('せん せい。'), 'せんせい');
    // ASCII de largura total como o NFKC deixa: caixa mantida.
    expect(PronunciationScore.normalize('ＡＢＣ'), 'ABC');
    // O ー fica.
    expect(PronunciationScore.normalize('コーヒー'), 'こーひー');
  });
}
