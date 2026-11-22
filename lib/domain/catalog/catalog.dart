import 'dart:convert';

import '../lessons/lesson_repository.dart';
import '../lessons/romaji.dart';

/// Tipo de um deck do catálogo.
enum CatalogDeckKind { kana, kanji }

/// Um cartão montado a partir de um item do catálogo. [reading] é sempre nula
/// (KANA-05): o verso do kanji já traz as leituras.
class CatalogCard {
  const CatalogCard({required this.front, required this.back}) : reading = null;

  final String front;
  final String back;
  final String? reading;
}

/// Palavra de exemplo de um kanji.
class KanjiExample {
  const KanjiExample({required this.writing, required this.kana, required this.translation});

  final String writing;
  final String kana;
  final String translation;
}

/// Um kanji do catálogo, com a frequência do KANJIDIC.
class KanjiEntry {
  const KanjiEntry({
    required this.kanji,
    required this.frequency,
    required this.meaning,
    required this.on,
    required this.kun,
    required this.example,
  });

  final String kanji;
  final int frequency;
  final String meaning;
  final List<String> on;
  final List<String> kun;
  final KanjiExample example;
}

/// Um deck do catálogo; [id] é o `catalogId` gravado no deck adicionado.
class CatalogDeck {
  const CatalogDeck({required this.id, required this.kind, this.kana = const [], this.kanji = const []});

  final String id;
  final CatalogDeckKind kind;

  /// Itens de um deck de kana, na ordem do catálogo.
  final List<String> kana;

  /// Itens de um deck de kanji, na ordem do catálogo.
  final List<KanjiEntry> kanji;

  int get cardCount => kind == CatalogDeckKind.kana ? kana.length : kanji.length;

  /// Cartões na ordem do catálogo. Kana: verso = romaji de digitação (KANA-03).
  /// Kanji: verso = significado, on, kun (se houver) e exemplo, uma linha cada (KANJI-03).
  List<CatalogCard> cards() => switch (kind) {
        CatalogDeckKind.kana => [for (final k in kana) CatalogCard(front: k, back: Romaji.fromKana(k))],
        CatalogDeckKind.kanji => [
            for (final k in kanji)
              CatalogCard(
                front: k.kanji,
                back: kanjiCardBack(meaning: k.meaning, on: k.on, kun: k.kun, example: k.example),
              ),
          ],
      };
}

/// Verso de um cartão de kanji (KANJI-03, e o deck "Kanji escritos" da 007): significado, on, kun e
/// exemplo, uma linha cada; on, kun e exemplo só quando há.
String kanjiCardBack({
  required String meaning,
  required List<String> on,
  required List<String> kun,
  KanjiExample? example,
}) =>
    [
      meaning,
      if (on.isNotEmpty) on.join('、'),
      if (kun.isNotEmpty) kun.join('、'),
      if (example != null) '${example.writing} (${example.kana}) ${example.translation}',
    ].join('\n');

/// O catálogo embutido (`assets/catalog/catalog_ja_v1.json`).
class Catalog {
  const Catalog({required this.language, required this.decks, required this.sources});

  final String language;
  final List<CatalogDeck> decks;
  final List<PackSource> sources;

  /// Lê o asset. Tipo ou versão de formato diferentes: [FormatException].
  static Catalog parse(String text) {
    final root = jsonDecode(text) as Map<String, Object?>;
    if (root['tipo'] != 'catalogo') {
      throw FormatException('Não é um catálogo: tipo "${root['tipo']}".');
    }
    if (root['versao_formato'] != 1) {
      throw FormatException('Versão de formato do catálogo não suportada: ${root['versao_formato']}.');
    }
    return Catalog(
      language: root['idioma'] as String,
      sources: [
        for (final s in (root['fontes'] as List<Object?>).cast<Map<String, Object?>>())
          PackSource(name: s['nome'] as String, license: s['licenca'] as String, site: s['site'] as String),
      ],
      decks: [for (final d in (root['decks'] as List<Object?>).cast<Map<String, Object?>>()) _deck(d)],
    );
  }

  static CatalogDeck _deck(Map<String, Object?> d) {
    final id = d['id'] as String;
    final items = d['itens'] as List<Object?>;
    switch (d['tipo']) {
      case 'kana':
        return CatalogDeck(id: id, kind: CatalogDeckKind.kana, kana: items.cast<String>());
      case 'kanji':
        return CatalogDeck(id: id, kind: CatalogDeckKind.kanji, kanji: [
          for (final k in items.cast<Map<String, Object?>>())
            KanjiEntry(
              kanji: k['kanji'] as String,
              frequency: k['frequencia'] as int,
              meaning: k['significado'] as String,
              on: (k['on'] as List<Object?>).cast<String>(),
              kun: (k['kun'] as List<Object?>).cast<String>(),
              example: _example(k['exemplo'] as Map<String, Object?>),
            ),
        ]);
      default:
        throw FormatException('Tipo de deck do catálogo desconhecido: "${d['tipo']}".');
    }
  }

  static KanjiExample _example(Map<String, Object?> e) => KanjiExample(
        writing: e['escrita'] as String,
        kana: e['kana'] as String,
        translation: e['traducao'] as String,
      );
}
