import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/speech/speech_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os kanji do deck Kanji básicos, lidos do catálogo real como o app lê.
Future<List<KanjiEntry>> catalogKanji() async {
  final catalog = Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));
  return catalog.decks.singleWhere((d) => d.id == 'kanji-basicos').kanji;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('VOZ-05 texto falado é a leitura ou a frente', () {
    // Com leitura: a leitura.
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '先生', reading: 'せんせい'), 'せんせい');
    // Sem leitura: a frente.
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '先生'), '先生');
    // Leitura vazia conta como sem leitura.
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '先生', reading: ''), '先生');
    // Leitura só com espaços também: a frente japonesa mantém os botões.
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '水', reading: ' '), '水');
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '水', reading: ' \t'), '水');
  });

  test('VOZ-06 kanji fala on, kun e exemplo', () async {
    final kanji = await catalogKanji();
    final nichi = kanji.singleWhere((k) => k.kanji == '日');
    expect(SpeechText.forKanji(nichi), 'にち、じつ。ひ、か。きょう');
    // O cartão do deck de kanji usa as leituras do catálogo, não a frente.
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '日', kanji: nichi), 'にち、じつ。ひ、か。きょう');
  });

  test('VOZ-06 kanji sem kun pula o trecho do kun', () async {
    final kanji = await catalogKanji();
    final gi = kanji.singleWhere((k) => k.kanji == '議');
    expect(gi.kun, isEmpty);
    expect(SpeechText.forKanji(gi), 'ぎ。かいぎ');
    for (final k in kanji.where((k) => k.kun.isEmpty)) {
      expect(SpeechText.forKanji(k), isNot(contains('。。')), reason: k.kanji);
    }
  });

  test('VOZ-08 deck que não é japonês sem botões', () {
    expect(SpeechText.forCard(language: DeckLanguage.en, front: 'dog', reading: 'dɒg'), isNull);
    expect(SpeechText.forCard(language: DeckLanguage.pt, front: 'cachorro'), isNull);
    // Mesmo com japonês no texto, deck que não é ja não fala.
    expect(SpeechText.forCard(language: DeckLanguage.en, front: '犬', reading: 'いぬ'), isNull);
  });

  test('VOZ-09 texto sem japonês sem botões', () {
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: 'dog'), isNull);
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '123'), isNull);
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: '犬', reading: 'inu'), isNull);
    expect(SpeechText.hasJapanese('dog 123'), isFalse);
    expect(SpeechText.hasJapanese('ねこ'), isTrue);
    expect(SpeechText.hasJapanese('コーヒー'), isTrue);
    expect(SpeechText.hasJapanese('日'), isTrue);
    expect(SpeechText.hasJapanese('Tシャツ'), isTrue);
    // Katakana de meia largura também é japonês e tem botões.
    expect(SpeechText.hasJapanese('ﾈｺ'), isTrue);
    expect(SpeechText.hasJapanese('ｦ'), isTrue);
    expect(SpeechText.hasJapanese('ﾟ'), isTrue);
    expect(SpeechText.forCard(language: DeckLanguage.ja, front: 'ﾈｺ'), 'ﾈｺ');
    // Letras e números de largura total não são kana.
    expect(SpeechText.hasJapanese('ＡＢＣ１２３'), isFalse);
  });

  test('VOZ-20 っ, ッ e ー não têm som; あ, ファ e きゃ têm', () {
    expect(SpeechText.kanaHasSound('っ'), isFalse);
    expect(SpeechText.kanaHasSound('ッ'), isFalse);
    expect(SpeechText.kanaHasSound('ー'), isFalse);
    expect(SpeechText.kanaHasSound('あ'), isTrue);
    expect(SpeechText.kanaHasSound('ファ'), isTrue);
    expect(SpeechText.kanaHasSound('きゃ'), isTrue);
  });
}
