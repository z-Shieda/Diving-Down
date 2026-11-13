import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/daily_queue_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O catálogo real, lido pelo mesmo caminho que o app usa (asset declarado no pubspec).
Future<Catalog> loadCatalog() async => Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));

Future<CatalogDeck> deck(String id) async => (await loadCatalog()).decks.singleWhere((d) => d.id == id);

/// O quadro escrito à mão, na ordem da spec (KANA-01, KANA-04).
const basic = [
  'あ', 'い', 'う', 'え', 'お', 'か', 'き', 'く', 'け', 'こ', 'さ', 'し', 'す', 'せ', 'そ', //
  'た', 'ち', 'つ', 'て', 'と', 'な', 'に', 'ぬ', 'ね', 'の', 'は', 'ひ', 'ふ', 'へ', 'ほ', //
  'ま', 'み', 'む', 'め', 'も', 'や', 'ゆ', 'よ', 'ら', 'り', 'る', 'れ', 'ろ', 'わ', 'を', 'ん',
];
const voiced = [
  'が', 'ぎ', 'ぐ', 'げ', 'ご', 'ざ', 'じ', 'ず', 'ぜ', 'ぞ', 'だ', 'ぢ', 'づ', 'で', 'ど', //
  'ば', 'び', 'ぶ', 'べ', 'ぼ', 'ぱ', 'ぴ', 'ぷ', 'ぺ', 'ぽ',
];
const combined = [
  'きゃ', 'きゅ', 'きょ', 'しゃ', 'しゅ', 'しょ', 'ちゃ', 'ちゅ', 'ちょ', 'にゃ', 'にゅ', 'にょ', //
  'ひゃ', 'ひゅ', 'ひょ', 'みゃ', 'みゅ', 'みょ', 'りゃ', 'りゅ', 'りょ', 'ぎゃ', 'ぎゅ', 'ぎょ', //
  'じゃ', 'じゅ', 'じょ', 'びゃ', 'びゅ', 'びょ', 'ぴゃ', 'ぴゅ', 'ぴょ',
];

/// Romaji de digitação de cada kana, escrito à mão na ordem de basic, voiced e combined (KANA-03).
const typingRomaji = [
  'a', 'i', 'u', 'e', 'o', 'ka', 'ki', 'ku', 'ke', 'ko', 'sa', 'shi', 'su', 'se', 'so', //
  'ta', 'chi', 'tsu', 'te', 'to', 'na', 'ni', 'nu', 'ne', 'no', 'ha', 'hi', 'fu', 'he', 'ho', //
  'ma', 'mi', 'mu', 'me', 'mo', 'ya', 'yu', 'yo', 'ra', 'ri', 'ru', 're', 'ro', 'wa', 'wo', 'n', //
  'ga', 'gi', 'gu', 'ge', 'go', 'za', 'ji', 'zu', 'ze', 'zo', 'da', 'di', 'du', 'de', 'do', //
  'ba', 'bi', 'bu', 'be', 'bo', 'pa', 'pi', 'pu', 'pe', 'po', //
  'kya', 'kyu', 'kyo', 'sha', 'shu', 'sho', 'cha', 'chu', 'cho', 'nya', 'nyu', 'nyo', //
  'hya', 'hyu', 'hyo', 'mya', 'myu', 'myo', 'rya', 'ryu', 'ryo', 'gya', 'gyu', 'gyo', //
  'ja', 'ju', 'jo', 'bya', 'byu', 'byo', 'pya', 'pyu', 'pyo',
];

/// Os 100 kanji de frequência 1 a 100 do KANJIDIC, nessa ordem, escritos à mão (KANJI-01).
const top100 = '日一国会人年大十二本中長出三同時政事自行社見月分議後前民生連五発間対上部東者党地合市業内相方四定今回新場金員九'
    '入選立開手米力学問高代明実円関決子動京全目表戦経通外最言氏現理調体化田当八六約主題下首意法';

/// Hiragana -> katakana pela tabela Unicode (U+3041..U+3096 -> U+30A1..U+30F6).
String toKatakana(String s) => String.fromCharCodes(s.runes.map((r) => r >= 0x3041 && r <= 0x3096 ? r + 0x60 : r));

final kanjiChar = RegExp(r'^[一-鿿々]$');
final katakanaList = RegExp(r'^[ァ-ヺー]+(、[ァ-ヺー]+)*$');
final hiraganaList = RegExp(r'^[ぁ-ゖー]+(、[ぁ-ゖー]+)*$');
final exampleLine = RegExp(r'^(\S+) \(([ぁ-ゖァ-ヺー]+)\) (.+)$');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('KANA-01 Hiragana tem os 104 kana do quadro', () async {
    final hiragana = await deck('hiragana');

    expect(basic.length + voiced.length + combined.length, 104);
    expect(hiragana.kind, CatalogDeckKind.kana);
    expect(hiragana.kana, [...basic, ...voiced, ...combined]);
    expect(hiragana.cardCount, 104);
  });

  test('KANA-02 Katakana tem os 104 equivalentes', () async {
    final hiragana = await deck('hiragana');
    final katakana = await deck('katakana');

    expect(katakana.kana, hasLength(104));
    for (var i = 0; i < 104; i++) {
      expect(katakana.kana[i], toKatakana(hiragana.kana[i]), reason: 'posição ${i + 1}');
    }
    expect(katakana.kana.take(3), ['ア', 'イ', 'ウ']);
    expect(katakana.kana.last, 'ピョ');
  });

  test('KANA-03 verso do kana é o romaji de digitação', () async {
    const expected = {
      'し': 'shi', 'ち': 'chi', 'つ': 'tsu', 'ふ': 'fu', 'を': 'wo', 'ん': 'n', 'しゃ': 'sha', 'じゃ': 'ja', //
      'あ': 'a', 'ぢ': 'di', 'づ': 'du', 'ぴょ': 'pyo',
    };
    for (final id in ['hiragana', 'katakana']) {
      final backs = {for (final c in (await deck(id)).cards()) c.front: c.back};
      for (final MapEntry(key: kana, value: romaji) in expected.entries) {
        final front = id == 'hiragana' ? kana : toKatakana(kana);
        expect(backs[front], romaji, reason: '$id $front');
      }
    }

    final board = [...basic, ...voiced, ...combined];
    expect(typingRomaji, hasLength(104));
    for (final id in ['hiragana', 'katakana']) {
      final cards = (await deck(id)).cards();
      expect(cards, hasLength(104), reason: id);
      for (var i = 0; i < 104; i++) {
        final front = id == 'hiragana' ? board[i] : toKatakana(board[i]);
        expect(cards[i].front, front, reason: '$id posição ${i + 1}');
        expect(cards[i].back, typingRomaji[i], reason: '$id $front');
      }
    }
  });

  test('KANA-04 kana chegam na ordem do quadro', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final hiragana = await deck('hiragana');

    final created = await CatalogService(db).add(hiragana, 'Hiragana');

    final cards = await CardService(db).listByDeck(created.id);
    expect(cards.map((c) => c.front), [...basic, ...voiced, ...combined]);
    final queue = await DailyQueueService(db).queueFor(created.id);
    expect(queue, hasLength(20));
    expect(queue.map((c) => c.front).toSet(), {
      'あ', 'い', 'う', 'え', 'お', 'か', 'き', 'く', 'け', 'こ', //
      'さ', 'し', 'す', 'せ', 'そ', 'た', 'ち', 'つ', 'て', 'と',
    });
  });

  test('KANJI-01 Kanji básicos tem os 100 mais frequentes em ordem', () async {
    final kanji = await deck('kanji-basicos');

    expect(kanji.kind, CatalogDeckKind.kanji);
    expect(kanji.kanji.map((k) => k.frequency), [for (var i = 1; i <= 100; i++) i]);
    expect(kanji.kanji.map((k) => k.kanji).toSet(), hasLength(100));
    expect(kanji.kanji.first.kanji, '日');
    expect(kanji.kanji.map((k) => k.kanji).toList(), top100.split(''));
    expect(kanji.cardCount, 100);
  });

  test('KANJI-02 frente do kanji é só o kanji', () async {
    final cards = (await deck('kanji-basicos')).cards();

    expect(cards, hasLength(100));
    for (final c in cards) {
      expect(c.front, matches(kanjiChar));
      expect(c.reading, isNull, reason: c.front);
    }
  });

  test('KANJI-03 verso do kanji tem significado, leituras e exemplo', () async {
    final cards = (await deck('kanji-basicos')).cards();

    final sun = cards.first.back.split('\n');
    expect(sun.take(3), ['dia; sol', 'ニチ、ジツ', 'ひ、か']);
    expect(sun, hasLength(4));
    final sunExample = exampleLine.firstMatch(sun.last);
    expect(sunExample, isNotNull, reason: sun.last);
    expect(sunExample!.group(1), contains('日'));
    expect(cards.first.front, '日');
    expect(sun, ['dia; sol', 'ニチ、ジツ', 'ひ、か', '今日 (きょう) hoje']);

    for (final c in cards) {
      final lines = c.back.split('\n');
      expect(lines.length, inInclusiveRange(3, 4), reason: c.front);
      expect(lines.first.trim(), isNotEmpty, reason: c.front);
      expect(lines[1], matches(katakanaList), reason: '${c.front} on');
      if (lines.length == 4) expect(lines[2], matches(hiraganaList), reason: '${c.front} kun');
      final example = exampleLine.firstMatch(lines.last);
      expect(example, isNotNull, reason: '${c.front} exemplo: ${lines.last}');
      expect(example!.group(1), contains(c.front), reason: '${c.front} exemplo');
      expect(example.group(3)!.trim(), isNotEmpty, reason: '${c.front} tradução');
    }
  });

  test('KANJI-04 todo kanji tem significado e leitura', () async {
    final kanji = (await deck('kanji-basicos')).kanji;

    for (final k in kanji) {
      expect(k.meaning.trim(), isNotEmpty, reason: k.kanji);
      expect(k.on.length + k.kun.length, greaterThan(0), reason: k.kanji);
    }
  });

  test('CRED-01 catálogo traz as fontes KANJIDIC e JMdict', () async {
    final catalog = await loadCatalog();

    expect(catalog.language, 'ja');
    expect(catalog.sources.map((s) => (s.name, s.license)), [
      ('KANJIDIC (EDRDG)', 'CC BY-SA 4.0'),
      ('JMdict (EDRDG)', 'CC BY-SA 4.0'),
    ]);
    for (final s in catalog.sources) {
      expect(s.site, startsWith('https://www.edrdg.org/'));
    }
    expect(catalog.decks.map((d) => d.id), ['hiragana', 'katakana', 'kanji-basicos']);
  });
}
