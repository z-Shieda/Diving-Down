import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/speech/pronunciation_score.dart';
import 'package:flutter_test/flutter_test.dart';

import 'speech_text_test.dart' show catalogKanji;

Card card(String front, String? reading) =>
    Card(id: 1, deckId: 1, front: front, back: 'x', reading: reading, createdAt: DateTime(2026),
        uuid: 'c1', updatedAt: 0, updatedBy: '');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('FALA-10 alvos incluem frente leitura e leituras do kanji', () async {
    expect(PronunciationScore.targetsFor(card('先生', 'せんせい'), null), ['先生', 'せんせい']);
    // Leitura em branco não entra.
    expect(PronunciationScore.targetsFor(card('先生', ' '), null), ['先生']);
    expect(PronunciationScore.targetsFor(card('先生', null), null), ['先生']);
    // Kanji do catálogo real: on em hiragana e kun.
    final nichi = (await catalogKanji()).singleWhere((k) => k.kanji == '日');
    final targets = PronunciationScore.targetsFor(card('日', null), nichi);
    expect(targets, ['日', 'にち', 'じつ', 'ひ', 'か']);
    expect(PronunciationScore.score(['ひ'], targets), 100);
    expect(PronunciationScore.score(['にち'], targets), 100);
  });
}
