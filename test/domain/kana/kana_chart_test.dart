import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O quadro montado com o catálogo real, lido pelo mesmo caminho que o app usa.
Future<KanaChart> chart(KanaScript script) async {
  final catalog = Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));
  return KanaChart.build(script, catalog.decks.singleWhere((d) => d.id == script.catalogId));
}

Future<List<String>> catalogKana(String id) async {
  final catalog = Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));
  return catalog.decks.singleWhere((d) => d.id == id).kana;
}

/// Katakana estendido da tabela de Assumptions da spec, na ordem dela.
const extended = {
  'ファ': 'fa', 'フィ': 'fi', 'フェ': 'fe', 'フォ': 'fo', 'ティ': 'ti', 'ディ': 'di', 'トゥ': 'tu', //
  'ドゥ': 'du', 'ウィ': 'wi', 'ウェ': 'we', 'ヴァ': 'va', 'ヴィ': 'vi', 'ヴ': 'vu', 'ヴェ': 've', //
  'ヴォ': 'vo', 'シェ': 'she', 'ジェ': 'je', 'チェ': 'che', 'ツァ': 'tsa', 'デュ': 'dyu', 'フュ': 'fyu',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('BOARD-01 quadro com grupos na ordem e extras', () async {
    final hira = await chart(KanaScript.hiragana);
    expect(hira.items, hasLength(105));
    expect(
      [for (final g in KanaGroup.values) hira.itemsOf(g).length],
      [46, 25, 33, 1],
    );
    expect(hira.items.map((i) => i.group).toList(), [
      ...List.filled(46, KanaGroup.basic),
      ...List.filled(25, KanaGroup.voiced),
      ...List.filled(33, KanaGroup.combo),
      KanaGroup.extra,
    ]);
    expect(hira.items.map((i) => i.kana).toList(), [...await catalogKana('hiragana'), 'っ']);

    final kata = await chart(KanaScript.katakana);
    expect(kata.items, hasLength(127));
    expect(
      [for (final g in KanaGroup.values) kata.itemsOf(g).length],
      [46, 25, 33, 23],
    );
    expect(kata.items.map((i) => i.kana).toList(), [
      ...await catalogKana('katakana'),
      'ッ',
      'ー',
      ...extended.keys,
    ]);
  });

  test('BOARD-01 linhas do hiragana: あ行 a ん行, が行 a ぱ行, uma por consoante nas combinações e Extras', () async {
    final hira = await chart(KanaScript.hiragana);
    expect(hira.rows.map((r) => r.label).toList(), [
      'あ行', 'か行', 'さ行', 'た行', 'な行', 'は行', 'ま行', 'や行', 'ら行', 'わ行', 'ん行', //
      'が行', 'ざ行', 'だ行', 'ば行', 'ぱ行', //
      'きゃ行', 'しゃ行', 'ちゃ行', 'にゃ行', 'ひゃ行', 'みゃ行', 'りゃ行', 'ぎゃ行', 'じゃ行', 'びゃ行', 'ぴゃ行', //
      'Extras',
    ]);
    expect(hira.rows.map((r) => r.group).toList(), [
      ...List.filled(11, KanaGroup.basic),
      ...List.filled(5, KanaGroup.voiced),
      ...List.filled(11, KanaGroup.combo),
      KanaGroup.extra,
    ]);
    final byLabel = {for (final r in hira.rows) r.label: r.items.map((i) => i.kana).toList()};
    expect(byLabel['あ行'], ['あ', 'い', 'う', 'え', 'お']);
    expect(byLabel['や行'], ['や', 'ゆ', 'よ']);
    expect(byLabel['わ行'], ['わ', 'を']);
    expect(byLabel['ん行'], ['ん']);
    expect(byLabel['ぱ行'], ['ぱ', 'ぴ', 'ぷ', 'ぺ', 'ぽ']);
    expect(byLabel['ぴゃ行'], ['ぴゃ', 'ぴゅ', 'ぴょ']);
    expect(byLabel['Extras'], ['っ']);
    for (final r in hira.rows) {
      expect(r.items.every((i) => i.row == r.id), isTrue, reason: r.label);
    }
    expect(hira.rows.map((r) => r.id).toSet(), hasLength(28));
  });

  test('BOARD-01 linhas do katakana: ア行 a ピャ行 e Extras com ッ, ー e o estendido', () async {
    final kata = await chart(KanaScript.katakana);
    expect(kata.rows, hasLength(28));
    expect(kata.rows.first.label, 'ア行');
    expect(kata.rows[10].label, 'ン行');
    expect(kata.rows[11].label, 'ガ行');
    expect(kata.rows[16].label, 'キャ行');
    expect(kata.rows[26].label, 'ピャ行');
    expect(kata.rows.last.label, 'Extras');
    expect(kata.rows.last.items.map((i) => i.kana).toList(), ['ッ', 'ー', ...extended.keys]);
  });

  test('domínio: BOARD-03 romaji dos básicos, ゛゜ e combinações no estilo da 005', () async {
    final hira = await chart(KanaScript.hiragana);
    final kata = await chart(KanaScript.katakana);
    String romaji(KanaChart c, String kana) => c.items.singleWhere((i) => i.kana == kana).romaji;
    expect(romaji(hira, 'あ'), 'a');
    expect(romaji(hira, 'し'), 'shi');
    expect(romaji(hira, 'を'), 'wo');
    expect(romaji(hira, 'ぢ'), 'di');
    expect(romaji(hira, 'しゃ'), 'sha');
    expect(romaji(hira, 'ぴょ'), 'pyo');
    expect(romaji(kata, 'シ'), 'shi');
    expect(romaji(kata, 'ジャ'), 'ja');
  });

  test('domínio: BOARD-03 romaji dos 21 do katakana estendido e ウォ ausente', () async {
    final kata = await chart(KanaScript.katakana);
    final extras = {
      for (final i in kata.itemsOf(KanaGroup.extra))
        if (i.sign == null) i.kana: i.romaji,
    };
    expect(extras, extended);
    expect(extras['ティ'], 'ti');
    expect(extras['ファ'], 'fa');
    expect(extras['ヴ'], 'vu');
    expect(extras['ジェ'], 'je');
    expect(kata.items.where((i) => i.kana == 'ウォ'), isEmpty);
    for (final i in kata.itemsOf(KanaGroup.extra).where((i) => i.sign == null)) {
      expect(i.words, isEmpty, reason: i.kana);
    }
  });

  test('domínio: BOARD-04 っ, ッ e ー com o sinal e as 4 palavras com romaji', () async {
    final hira = await chart(KanaScript.hiragana);
    final kata = await chart(KanaScript.katakana);
    KanaItem item(KanaChart c, String kana) => c.items.singleWhere((i) => i.kana == kana);
    List<(String, String)> words(KanaItem i) => [for (final w in i.words) (w.kana, w.romaji)];

    final tsu = item(hira, 'っ');
    expect((tsu.sign, tsu.romaji, tsu.group, tsu.row), (KanaSign.doubleConsonant, '', KanaGroup.extra, KanaChart.extraRowId));
    expect(words(tsu), [('きって', 'kitte'), ('がっこう', 'gakkou'), ('ざっし', 'zasshi'), ('いっぱい', 'ippai')]);

    final kataTsu = item(kata, 'ッ');
    expect((kataTsu.sign, kataTsu.romaji), (KanaSign.doubleConsonant, ''));
    expect(words(kataTsu), [('ベッド', 'beddo'), ('カップ', 'kappu'), ('ネット', 'netto'), ('ロボット', 'robotto')]);

    final long = item(kata, 'ー');
    expect((long.sign, long.romaji), (KanaSign.longVowel, ''));
    expect(words(long), [('コーヒー', 'koohii'), ('ケーキ', 'keeki'), ('ルール', 'ruuru'), ('スーパー', 'suupaa')]);

    expect(hira.items.where((i) => i.kana == 'ー'), isEmpty);
    expect([for (final i in hira.items) if (i.sign != null) i.kana], ['っ']);
    expect([for (final i in kata.items) if (i.sign != null) i.kana], ['ッ', 'ー']);
  });
}
