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

  test('FALA-09 calcula a porcentagem pela distância de edição', () {
    expect(PronunciationScore.score(['せんせい'], ['せんせい']), 100);
    expect(PronunciationScore.score(['せんせ'], ['せんせい']), 75);
    expect(PronunciationScore.score(['センセイ'], ['せんせい']), 100);
    expect(PronunciationScore.score(['先生'], ['先生']), 100);
    expect(PronunciationScore.score(['ねこ'], ['せんせい']), 0);
    // Arredondamento: 2 de 3 certos = 66,7 → 67.
    expect(PronunciationScore.score(['せん'], ['せんせ']), 67);
    // Várias alternativas: vale a maior.
    expect(PronunciationScore.score(['ねこ', 'せんせい'], ['せんせい']), 100);
    // Vários alvos: vale o mais parecido.
    expect(PronunciationScore.score(['せんせい'], ['先生', 'せんせい']), 100);
    // Lista vazia ou texto vazio → 0.
    expect(PronunciationScore.score([], ['せんせい']), 0);
    expect(PronunciationScore.score(['せんせい'], []), 0);
    expect(PronunciationScore.score([''], ['せんせい']), 0);
    expect(PronunciationScore.score(['せんせい'], ['']), 0);
    expect(PronunciationScore.score(['。'], ['せんせい']), 0);
  });
}
