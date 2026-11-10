import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/database.dart';

/// Versão do formato do arquivo de exportação (design.md, Export Format).
const exportFormatVersion = 2;

/// Como cada resposta aparece no arquivo.
const gradeFileNames = {
  Grade.again: 'errei',
  Grade.hard: 'dificil',
  Grade.good: 'bom',
  Grade.easy: 'facil',
};

/// Gera o arquivo JSON de um deck com cartões e revisões (EXP-01).
class ExportService {
  ExportService(this._db);

  final AppDatabase _db;

  Future<String> exportDeck(int deckId) async {
    final deck = await (_db.select(_db.decks)..where((d) => d.id.equals(deckId))).getSingle();
    final cards = await (_db.select(_db.cards)
          ..where((c) => c.deckId.equals(deckId))
          ..orderBy([(c) => OrderingTerm(expression: c.id)]))
        .get();
    final position = {for (var i = 0; i < cards.length; i++) cards[i].id: i};
    final reviews = await (_db.select(_db.reviews)
          ..where((r) => r.cardId.isIn(position.keys))
          ..orderBy([(r) => OrderingTerm(expression: r.id)]))
        .get();

    return jsonEncode({
      'versao_formato': exportFormatVersion,
      'deck': {'nome': deck.name, 'idioma': deck.language.name, 'limite_novos': deck.newCardsPerDay},
      'cartoes': [
        for (final c in cards) {'frente': c.front, 'verso': c.back, 'leitura': c.reading},
      ],
      'revisoes': [
        for (final r in reviews)
          {
            'cartao': position[r.cardId],
            'resposta': gradeFileNames[r.grade],
            'treino': r.isPractice,
            'data': r.reviewedAt.toUtc().toIso8601String(),
          },
      ],
    });
  }
}
