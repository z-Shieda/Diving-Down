import 'dart:io';

import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:diving_down/domain/writing/segmenter.dart';
import 'package:diving_down/domain/writing/word_dictionary.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O segmentador com os dados reais do app: JMdict, lições e kanji.
Future<Segmenter> loadSegmenter() async {
  final packs = [
    for (final name in ['pack_ja_v1.json', 'pack_ja_v2.json'])
      LessonPack.parse(await rootBundle.loadString('assets/lessons/$name')),
  ];
  final words = WordDictionary.build(
    jmdictJson: await rootBundle.loadString('assets/writing/words_v1.json'),
    lessonWords: [for (final l in LessonPack.combine(packs).lessons) ...l.words],
  );
  return Segmenter(words, KanjiDictionary.parse(await rootBundle.loadString('assets/writing/kanji_v1.json')));
}

/// Qualquer tentativa de abrir conexão falha no teste.
class _NoNetwork extends HttpOverrides {
  int attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw const SocketException('sem rede no teste');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FRASE-03 palavra por palavra com os quatro campos', () async {
    final pieces = (await loadSegmenter()).split('日本語を勉強します');

    expect([for (final p in pieces) p.surface], ['日本語', 'を', '勉強', 'します']);
    final nihongo = pieces[0];
    expect(nihongo.kana, 'にほんご');
    expect(nihongo.romaji, 'nihongo');
    expect(nihongo.meaning, isNotEmpty);
    final study = pieces[2];
    expect(study.kana, 'べんきょう');
    expect(study.romaji, 'benkyou');
    expect(study.meaning, 'estudo');
    expect(study.meaningIsEnglish, isFalse);
    final shimasu = pieces[3];
    expect(shimasu.dictionaryForm, 'する');
    expect(shimasu.kana, 'します');
    expect(shimasu.romaji, 'shimasu');
    expect(shimasu.meaning, 'fazer');
    for (final p in pieces) {
      expect(p.kana, isNotEmpty, reason: p.surface);
      expect(p.romaji, isNotEmpty, reason: p.surface);
      expect(p.meaning, isNotEmpty, reason: p.surface);
    }
  });

  test('FRASE-06 formas conjugadas acham o dicionário', () async {
    final seg = await loadSegmenter();
    WordPiece only(String s) {
      final pieces = seg.split(s);
      expect(pieces, hasLength(1), reason: s);
      expect(pieces.single.surface, s);
      return pieces.single;
    }

    // -masu.
    final shimasu = only('します');
    expect(shimasu.dictionaryForm, 'する');
    expect(shimasu.meaning, 'fazer');
    // -te: 勉強 é a palavra e して é する.
    final te = seg.split('勉強して');
    expect([for (final p in te) p.surface], ['勉強', 'して']);
    expect(te[1].dictionaryForm, 'する');
    expect(te[1].kana, 'して');
    expect(te[1].romaji, 'shite');
    // -nai no passado (ichidan).
    final tabenakatta = only('食べなかった');
    expect(tabenakatta.dictionaryForm, '食べる');
    expect(tabenakatta.kana, 'たべなかった');
    expect(tabenakatta.romaji, 'tabenakatta');
    expect(tabenakatta.meaning, 'comer');
    // -kunai (adjetivo -i).
    final takakunai = only('高くない');
    expect(takakunai.dictionaryForm, '高い');
    expect(takakunai.kana, 'たかくない');
    expect(takakunai.meaning, 'alto; caro');
    // -ta, -te e -masu de godan, 行く e 来る.
    expect(only('飲みました').dictionaryForm, '飲む');
    expect(only('書いて').dictionaryForm, '書く');
    expect(only('行った').dictionaryForm, '行く');
    expect(only('行った').kana, 'いった');
    expect(only('来ます').dictionaryForm, '来る');
    expect(only('来ます').kana, 'きます');
    expect(only('高かった').dictionaryForm, '高い');
    expect(only('高く').dictionaryForm, '高い');
    // 来る escrito em kana.
    for (final (written, kana) in [('きます', 'きます'), ('きた', 'きた'), ('こない', 'こない'), ('きて', 'きて')]) {
      final kuru = only(written);
      expect(kuru.dictionaryForm, '来る', reason: written);
      expect(kuru.kana, kana, reason: written);
      expect(kuru.meaningIsEnglish, isFalse, reason: '$written: 来る está nas lições');
    }
    // Godan ambíguo: った e って de 分かる, não de 分かつ.
    expect(only('分かった').dictionaryForm, '分かる');
    expect(only('分かった').kana, 'わかった');
    expect(only('分かって').dictionaryForm, '分かる');
    // E os que só existem em う ou つ continuam achados.
    expect(only('待った').dictionaryForm, '待つ');
    expect(only('買って').dictionaryForm, '買う');
  });

  test('FRASE-07 caractere sem palavra aparece sozinho', () async {
    final seg = await loadSegmenter();

    // 与 não é palavra do dicionário: sozinho, com as leituras e o significado do kanji.
    final kanji = seg.split('与');
    expect(kanji, hasLength(1));
    final yo = kanji.single;
    expect(yo.surface, '与');
    expect(yo.kana, 'ヨ、あた(える)、あずか(る)、くみ(する)、ともに');
    expect(yo.romaji, 'yo, ata(eru), azuka(ru), kumi(suru), tomoni');
    expect(yo.meaning, 'conferir; participar em; prêmio; dar; fornecer; causa; presente; dádiva');
    expect(yo.meaningIsEnglish, isFalse);

    // 丞 não tem português: o inglês do kanji, marcado.
    final jou = seg.split('丞').single;
    expect(jou.meaning, 'help');
    expect(jou.meaningIsEnglish, isTrue);

    // ぬ sozinho não é palavra: só o romaji.
    final nu = seg.split('ぬ').single;
    expect(nu.surface, 'ぬ');
    expect(nu.romaji, 'nu');
    expect(nu.kana, isEmpty);
    expect(nu.meaning, isEmpty);

    // No meio da frase, o caractere solto fica entre as palavras.
    expect([for (final p in seg.split('与を勉強')) p.surface], ['与', 'を', '勉強']);
  });

  test('FRASE-15 palavra por palavra sem rede', () async {
    final seg = await loadSegmenter();
    final network = _NoNetwork();

    final pieces = HttpOverrides.runZoned(() => seg.split('日本語を勉強します'), createHttpClient: network.createHttpClient);

    expect(network.attempts, 0);
    expect([for (final p in pieces) p.meaning], everyElement(isNotEmpty));
    expect(pieces.last.meaning, 'fazer');
  });
}
