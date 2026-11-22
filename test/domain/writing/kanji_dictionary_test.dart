import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O dicionário real, lido do asset como o app lê.
Future<KanjiDictionary> loadDictionary() async =>
    KanjiDictionary.parse(await rootBundle.loadString('assets/writing/kanji_v1.json'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('INFO-01 tradução mostra leituras romaji e significado', () async {
    final info = (await loadDictionary()).lookup('日')!;

    expect(info.character, '日');
    expect(info.isKana, isFalse);
    expect(info.onKana, ['ニチ', 'ジツ']);
    expect(info.onRomaji, ['nichi', 'jitsu']);
    // ひ e か, com o hífen de sufixo do KANJIDIC2 (spec: "o hífen de prefixo/sufixo fica").
    expect(info.kunKana, ['ひ', '-び', '-か']);
    expect(info.kunRomaji, ['hi', '-bi', '-ka']);
    expect(info.meaningPt, startsWith('dia; sol'));
    expect(info.meaningPt, 'dia; sol; Japão');
  });

  test('INFO-02 okurigana entre parênteses', () async {
    final dict = await loadDictionary();
    final one = dict.lookup('一')!;

    final i = one.kunKana.indexOf('ひと(つ)');
    expect(i, isNonNegative, reason: '${one.kunKana}');
    expect(one.kunRomaji[i], 'hito(tsu)');
    expect(one.kunKana, isNot(contains('ひと.つ')));
    // Prefixo com hífen e sem okurigana fica como está: ひと-.
    expect(one.kunKana, contains('ひと-'));
    expect(one.kunRomaji, contains('hito-'));

    final eat = dict.lookup('食')!;
    final j = eat.kunKana.indexOf('た(べる)');
    expect(j, isNonNegative, reason: '${eat.kunKana}');
    expect(eat.kunRomaji[j], 'ta(beru)');
  });

  test('INFO-03 sem português mostra o inglês', () async {
    final dict = await loadDictionary();
    final ox = dict.lookup('丑')!;

    expect(ox.meaningPt, isEmpty);
    expect(ox.meaningEn, 'sign of the ox or cow; 1-3AM; second sign of Chinese zodiac');
    expect(ox.onKana, ['チュウ']);
    expect(ox.kunKana, ['うし']);
    // Com português, o português é o significado; o inglês fica guardado à parte.
    expect(dict.lookup('日')!.meaningEn, 'day; sun; Japan; counter for days');
  });

  test('INFO-04 kana mostra kana e romaji', () async {
    final dict = await loadDictionary();

    for (final (kana, romaji) in [('あ', 'a'), ('ア', 'a'), ('し', 'shi'), ('ン', 'n'), ('が', 'ga'), ('ヅ', 'du')]) {
      final info = dict.lookup(kana)!;
      expect(info.isKana, isTrue, reason: kana);
      expect(info.character, kana);
      expect(info.romaji, romaji, reason: kana);
      expect(info.onKana, isEmpty);
      expect(info.kunKana, isEmpty);
      expect(info.meaningPt, isEmpty);
    }
  });

  test('INFO-05 primeira leitura para ouvir', () async {
    final dict = await loadDictionary();

    expect(dict.lookup('日')!.firstReading, 'ニチ');
    expect(dict.lookup('あ')!.firstReading, 'あ');
    // Kanji só com kun (畑: はた, はたけ): a 1ª kun, sem ponto nem hífen.
    final field = dict.lookup('畑')!;
    expect(field.onKana, isEmpty);
    expect(field.firstReading, 'はた');
  });

  test('INFO-07 kanji fora do conjunto avisa sem dados', () async {
    final dict = await loadDictionary();

    // 嘘 e 龘 não são Jōyō nem jinmeiyō: sem leitura e significado no app.
    expect(dict.lookup('嘘'), isNull);
    expect(dict.lookup('龘'), isNull);
    expect(dict.lookup('勉強'), isNull);
    expect(dict.lookup(''), isNull);
    expect(dict.lookup('勉'), isNotNull);
  });
}
