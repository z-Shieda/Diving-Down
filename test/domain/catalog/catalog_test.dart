import 'dart:convert';

import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> catalogJson() => {
      'tipo': 'catalogo',
      'versao_formato': 1,
      'idioma': 'ja',
      'fontes': [
        {'nome': 'KANJIDIC (EDRDG)', 'licenca': 'CC BY-SA 4.0', 'site': 'https://www.edrdg.org/'},
      ],
      'decks': [
        {
          'id': 'hiragana',
          'tipo': 'kana',
          'itens': ['し', 'ん', 'しゃ', 'じゃ'],
        },
        {
          'id': 'katakana',
          'tipo': 'kana',
          'itens': ['ツ', 'ア'],
        },
        {
          'id': 'kanji-basicos',
          'tipo': 'kanji',
          'itens': [
            {
              'kanji': '日',
              'frequencia': 1,
              'significado': 'dia; sol',
              'on': ['ニチ', 'ジツ'],
              'kun': ['ひ', 'か'],
              'exemplo': {'escrita': '日本', 'kana': 'にほん', 'traducao': 'Japão'},
            },
            {
              'kanji': '議',
              'frequencia': 2,
              'significado': 'deliberação; consulta',
              'on': ['ギ'],
              'kun': <String>[],
              'exemplo': {'escrita': '会議', 'kana': 'かいぎ', 'traducao': 'reunião'},
            },
          ],
        },
      ],
    };

Catalog parse([Map<String, Object?>? json]) => Catalog.parse(jsonEncode(json ?? catalogJson()));

CatalogDeck deck(String id) => parse().decks.firstWhere((d) => d.id == id);

void main() {
  test('KANA-03 verso do kana é o romaji de digitação', () {
    expect(deck('hiragana').cards().map((c) => (c.front, c.back)), [
      ('し', 'shi'),
      ('ん', 'n'),
      ('しゃ', 'sha'),
      ('じゃ', 'ja'),
    ]);
    expect(deck('katakana').cards().map((c) => (c.front, c.back)), [('ツ', 'tsu'), ('ア', 'a')]);
  });

  test('KANA-05 cartões do catálogo não têm leitura', () {
    for (final d in parse().decks) {
      for (final c in d.cards()) {
        expect(c.reading, isNull, reason: '${d.id} ${c.front}');
      }
    }
  });

  test('KANJI-02 frente do kanji é só o kanji', () {
    expect(deck('kanji-basicos').cards().map((c) => c.front), ['日', '議']);
  });

  test('KANJI-03 verso do kanji tem significado, on, kun e exemplo em linhas', () {
    expect(deck('kanji-basicos').cards().first.back, 'dia; sol\nニチ、ジツ\nひ、か\n日本 (にほん) Japão');
  });

  test('KANJI-03 kanji sem kun não tem a linha de kun', () {
    expect(deck('kanji-basicos').cards()[1].back, 'deliberação; consulta\nギ\n会議 (かいぎ) reunião');
  });

  test('CAT-01 cardCount conta os itens de cada deck', () {
    final catalog = parse();
    expect(catalog.decks.map((d) => (d.id, d.kind, d.cardCount)), [
      ('hiragana', CatalogDeckKind.kana, 4),
      ('katakana', CatalogDeckKind.kana, 2),
      ('kanji-basicos', CatalogDeckKind.kanji, 2),
    ]);
    expect(catalog.decks.map((d) => d.cards().length), [4, 2, 2]);
    expect(catalog.language, 'ja');
    expect(catalog.sources.map((s) => (s.name, s.license, s.site)), [
      ('KANJIDIC (EDRDG)', 'CC BY-SA 4.0', 'https://www.edrdg.org/'),
    ]);
    expect(deck('kanji-basicos').kanji.map((k) => k.frequency), [1, 2]);
  });

  test('catálogo com tipo diferente é recusado', () {
    expect(() => parse(catalogJson()..['tipo'] = 'licao'), throwsFormatException);
  });

  test('catálogo com versão de formato diferente é recusado', () {
    expect(() => parse(catalogJson()..['versao_formato'] = 2), throwsFormatException);
  });
}
