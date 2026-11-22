import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os traços crus de `strokes_v1.bin`, lidos byte a byte pelo formato do README do gerador:
/// `DDWS`, versão u8, nº de caracteres u32; por caractere, ponto de código u32 e nº de traços u8;
/// por traço, nº de pontos u16 e os pontos (x u8, y u8). Little-endian.
Future<Map<String, List<List<(int, int)>>>> rawStrokes() async {
  final data = await rootBundle.load('assets/writing/strokes_v1.bin');
  expect(String.fromCharCodes(data.buffer.asUint8List(data.offsetInBytes, 4)), 'DDWS');
  expect(data.getUint8(4), 1);
  final count = data.getUint32(5, Endian.little);
  var o = 9;
  final out = <String, List<List<(int, int)>>>{};
  for (var i = 0; i < count; i++) {
    final char = String.fromCharCode(data.getUint32(o, Endian.little));
    final strokes = data.getUint8(o + 4);
    o += 5;
    final list = <List<(int, int)>>[];
    for (var s = 0; s < strokes; s++) {
      final points = data.getUint16(o, Endian.little);
      o += 2;
      list.add([for (var p = 0; p < points; p++) (data.getUint8(o + 2 * p), data.getUint8(o + 2 * p + 1))]);
      o += 2 * points;
    }
    out[char] = list;
  }
  expect(o, data.lengthInBytes, reason: 'sobra ou falta no fim do arquivo');
  return out;
}

Future<Map<String, Object?>> rawJson(String name) async =>
    jsonDecode(await rootBundle.loadString('assets/writing/$name')) as Map<String, Object?>;

Future<Map<String, Map<String, Object?>>> rawKanji() async =>
    ((await rawJson('kanji_v1.json'))['kanji'] as Map<String, Object?>).cast<String, Map<String, Object?>>();

/// Hiragana U+3041..U+3096 e katakana U+30A1..U+30FA: os 176 kana do conjunto (spec).
final kana = [
  for (var c = 0x3041; c <= 0x3096; c++) String.fromCharCode(c),
  for (var c = 0x30A1; c <= 0x30FA; c++) String.fromCharCode(c),
];

/// Um ideograma, inclusive fora do plano básico (𠮟 é Jōyō, U+20B9F).
final kanjiChar = RegExp(r'^\p{Script=Han}$', unicode: true);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('REC-06 conjunto tem os kanji Jōyō e jinmeiyō do KanjiVG e os 176 kana', () async {
    final strokes = await rawStrokes();
    final kanji = await rawKanji();

    expect(kana, hasLength(176));
    // 2.136 Jōyō + 863 jinmeiyō, dos quais o KanjiVG r20260714 tem 2.910 (spec, Assumptions).
    expect(kanji, hasLength(2910));
    for (final k in kanji.keys) {
      expect(k, matches(kanjiChar));
    }
    expect(strokes.keys.toSet(), {...kanji.keys, ...kana});
    // Kanji comuns do Jōyō e de nomes estão; fora do Jōyō e do jinmeiyō não.
    expect(strokes.keys, containsAll(['日', '本', '語', '勉', '強', '丑', 'あ', 'ア', 'ん', 'ヺ']));
    expect(strokes.keys, isNot(contains('龘')));
    expect(strokes.keys, isNot(contains('嘘')));
  });

  test('ORD-10 todo caractere tem traços', () async {
    final strokes = await rawStrokes();

    expect(strokes, hasLength(2910 + 176));
    for (final MapEntry(key: char, value: list) in strokes.entries) {
      expect(list, isNotEmpty, reason: char);
      for (final s in list) {
        expect(s, isNotEmpty, reason: char);
        for (final (x, y) in s) {
          expect(x, inInclusiveRange(0, 108), reason: char);
          expect(y, inInclusiveRange(0, 108), reason: char);
        }
      }
    }
    // Nº de traços e sentido do KanjiVG: 一 é um traço da esquerda para a direita;
    // 日 tem 4, o 1º desce pela esquerda; 語 tem 14; あ tem 3.
    expect(strokes['一'], hasLength(1));
    expect(strokes['一']!.single.first.$1, lessThan(strokes['一']!.single.last.$1 - 50));
    expect(strokes['日'], hasLength(4));
    expect(strokes['日']![0].first.$2, lessThan(strokes['日']![0].last.$2 - 40));
    expect(strokes['語'], hasLength(14));
    expect(strokes['あ'], hasLength(3));
  });

  test('INFO-06 todo kanji tem significado em português ou inglês', () async {
    final kanji = await rawKanji();

    for (final MapEntry(key: k, value: v) in kanji.entries) {
      final pt = (v['pt'] as List<Object?>).cast<String>();
      final en = (v['en'] as List<Object?>).cast<String>();
      expect(pt.isNotEmpty || en.isNotEmpty, isTrue, reason: k);
      for (final m in [...pt, ...en]) {
        expect(m.trim(), isNotEmpty, reason: k);
      }
      expect(v.containsKey('pt_app'), isFalse, reason: k);
    }
    // Português do KANJIDIC2 quando ele tem; sem ele, pt vazio e o inglês do KANJIDIC2.
    expect(kanji['日']!['pt'], ['dia', 'sol', 'Japão']);
    expect(kanji['日']!['en'], ['day', 'sun', 'Japan', 'counter for days']);
    expect(kanji['丑']!['pt'], isEmpty);
    expect(kanji['丑']!['en'], ['sign of the ox or cow', '1-3AM', 'second sign of Chinese zodiac']);
    // Leituras do KANJIDIC2 com o ponto do okurigana (INFO-02 usa).
    expect(kanji['日']!['on'], ['ニチ', 'ジツ']);
    expect(kanji['一']!['kun'], contains('ひと.つ'));
  });

  test('FRASE-05 palavras do JMdict com escrita, kana e até 3 significados em inglês', () async {
    final root = await rawJson('words_v1.json');
    final words = (root['palavras'] as List<Object?>).cast<Map<String, Object?>>();

    expect(words.length, greaterThan(15000));
    for (final w in words) {
      expect((w['escrita'] as String).trim(), isNotEmpty);
      expect(w['kana'] as String, matches(RegExp(r'^[ぁ-ゖァ-ヺー・ゝゞヽヾ]+$')), reason: '${w['escrita']}');
      final meanings = (w['significados'] as List<Object?>).cast<String>();
      expect(meanings.length, inInclusiveRange(1, 3), reason: '${w['escrita']}');
    }
    final study = words.firstWhere((w) => w['escrita'] == '勉強');
    expect(study['kana'], 'べんきょう');
    expect(study['significados'], contains('study'));
    final names = [for (final s in (root['fontes'] as List<Object?>).cast<Map<String, Object?>>()) s['nome']];
    expect(names, ['JMdict (EDRDG)']);
  });
}
