import '../catalog/catalog.dart';
import '../lessons/romaji.dart';

/// Os dois alfabetos; [catalogId] é o id do deck no catálogo da 005.
enum KanaScript {
  hiragana('hiragana'),
  katakana('katakana');

  const KanaScript(this.catalogId);

  final String catalogId;
}

/// Grupos do quadro, na ordem em que aparecem (BOARD-01).
enum KanaGroup { basic, voiced, combo, extra }

/// O que faz um sinal sem romaji próprio (BOARD-04).
enum KanaSign { doubleConsonant, longVowel }

/// Palavra de exemplo de um sinal, com o romaji de [Romaji.fromKana].
class KanaWord {
  const KanaWord(this.kana, this.romaji);

  final String kana;
  final String romaji;
}

/// Um kana do quadro. Os sinais (っ, ッ, ー) têm [romaji] vazio, [sign] e 4 [words].
class KanaItem {
  const KanaItem({
    required this.kana,
    required this.romaji,
    required this.group,
    required this.row,
    this.sign,
    this.words = const [],
  });

  final String kana;
  final String romaji;
  final KanaGroup group;

  /// Id da [KanaRow] do item.
  final String row;
  final KanaSign? sign;
  final List<KanaWord> words;
}

/// Uma linha do quadro (あ行, きゃ行, Extras), marcável no quiz.
class KanaRow {
  const KanaRow({required this.id, required this.label, required this.group, required this.items});

  final String id;

  /// Primeiro kana + "行"; a linha de extras tem "Extras" (a tela traduz).
  final String label;
  final KanaGroup group;
  final List<KanaItem> items;
}

/// O quadro de um alfabeto: os 104 kana do catálogo e os extras.
class KanaChart {
  KanaChart._(this.script, this.rows) : items = [for (final r in rows) ...r.items];

  final KanaScript script;
  final List<KanaRow> rows;
  final List<KanaItem> items;

  List<KanaItem> itemsOf(KanaGroup group) => [for (final i in items) if (i.group == group) i];

  /// Id da linha de extras.
  static const extraRowId = 'extra';

  /// Tamanho das linhas dos 104 kana do catálogo, na ordem do quadro da 005:
  /// básicos (46), ゛゜ (25) e combinações (33, uma linha por consoante).
  static const _rowSizes = [
    (KanaGroup.basic, [5, 5, 5, 5, 5, 5, 5, 3, 5, 2, 1]),
    (KanaGroup.voiced, [5, 5, 5, 5, 5]),
    (KanaGroup.combo, [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3]),
  ];

  /// Katakana estendido e romaji (Assumptions da spec). ウォ fica de fora.
  static const extended = [
    ('ファ', 'fa'), ('フィ', 'fi'), ('フェ', 'fe'), ('フォ', 'fo'), ('ティ', 'ti'), ('ディ', 'di'), //
    ('トゥ', 'tu'), ('ドゥ', 'du'), ('ウィ', 'wi'), ('ウェ', 'we'), ('ヴァ', 'va'), ('ヴィ', 'vi'), //
    ('ヴ', 'vu'), ('ヴェ', 've'), ('ヴォ', 'vo'), ('シェ', 'she'), ('ジェ', 'je'), ('チェ', 'che'), //
    ('ツァ', 'tsa'), ('デュ', 'dyu'), ('フュ', 'fyu'),
  ];

  static const _smallTsuWords = ['きって', 'がっこう', 'ざっし', 'いっぱい'];
  static const _smallTsuKatakanaWords = ['ベッド', 'カップ', 'ネット', 'ロボット'];
  static const _longVowelWords = ['コーヒー', 'ケーキ', 'ルール', 'スーパー'];

  static KanaChart build(KanaScript script, CatalogDeck deck) {
    final rows = <KanaRow>[];
    var i = 0;
    for (final (group, sizes) in _rowSizes) {
      for (final size in sizes) {
        final kana = deck.kana.sublist(i, i + size);
        i += size;
        final id = kana.first;
        rows.add(KanaRow(id: id, label: '$id行', group: group, items: [
          for (final k in kana) KanaItem(kana: k, romaji: Romaji.fromKana(k), group: group, row: id),
        ]));
      }
    }
    rows.add(KanaRow(id: extraRowId, label: 'Extras', group: KanaGroup.extra, items: _extras(script)));
    return KanaChart._(script, rows);
  }

  static List<KanaItem> _extras(KanaScript script) {
    KanaItem sign(String kana, KanaSign sign, List<String> words) => KanaItem(
          kana: kana,
          romaji: '',
          group: KanaGroup.extra,
          row: extraRowId,
          sign: sign,
          words: [for (final w in words) KanaWord(w, Romaji.fromKana(w))],
        );
    return switch (script) {
      KanaScript.hiragana => [sign('っ', KanaSign.doubleConsonant, _smallTsuWords)],
      KanaScript.katakana => [
          sign('ッ', KanaSign.doubleConsonant, _smallTsuKatakanaWords),
          sign('ー', KanaSign.longVowel, _longVowelWords),
          for (final (kana, romaji) in extended)
            KanaItem(kana: kana, romaji: romaji, group: KanaGroup.extra, row: extraRowId),
        ],
    };
  }
}
