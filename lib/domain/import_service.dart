import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/database.dart';
import 'deck_service.dart';
import 'export_service.dart';
import 'rule_error.dart';

/// Lê o arquivo JSON versão 1 e cria um deck novo (EXP-02 a EXP-05).
///
/// O arquivo inteiro é validado antes de gravar; a gravação roda em transação.
/// Qualquer problema lança [RuleCode.invalidImport] com o motivo e não muda nada.
class ImportService {
  ImportService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<Deck> importDeck(String file) async {
    final parsed = _parse(file);
    final decks = DeckService(_db);

    return _db.transaction(() async {
      final name = await _freeName(decks, parsed.name);
      final createdAt = _now();
      final deck = await _db.into(_db.decks).insertReturning(DecksCompanion.insert(
            name: name,
            language: parsed.language,
            createdAt: createdAt,
          ));
      final cardIds = <int>[];
      for (final c in parsed.cards) {
        cardIds.add(await _db.into(_db.cards).insert(CardsCompanion.insert(
              deckId: deck.id,
              front: c.front,
              back: c.back,
              reading: Value(c.reading),
              createdAt: createdAt,
            )));
      }
      for (final r in parsed.reviews) {
        await _db.into(_db.reviews).insert(ReviewsCompanion.insert(
              cardId: cardIds[r.card],
              grade: r.grade,
              reviewedAt: r.at,
            ));
      }
      return deck;
    });
  }

  /// EXP-04/EXP-05: `nome`, depois `nome (cópia)`, `nome (cópia 2)`, `nome (cópia 3)`...
  static Future<String> _freeName(DeckService decks, String name) async {
    if (!await decks.nameTaken(name)) return name;
    var candidate = '$name (cópia)';
    for (var n = 2; await decks.nameTaken(candidate); n++) {
      candidate = '$name (cópia $n)';
    }
    return candidate;
  }

  static _ParsedDeck _parse(String file) {
    final Object? root;
    try {
      root = jsonDecode(file);
    } on FormatException {
      throw _invalid(ImportReason.notJson, 'o arquivo não é JSON');
    }
    if (root is! Map<String, Object?>) throw _invalid(ImportReason.notObject, 'o arquivo não é um objeto JSON');

    final version = root['versao_formato'];
    if (version != 1 && version != exportFormatVersion) {
      throw _invalid(ImportReason.unknownVersion, 'versão de formato desconhecida: $version', '$version');
    }

    final deck = root['deck'];
    if (deck is! Map<String, Object?>) throw _invalid(ImportReason.missingDeck, 'falta o deck');
    final name = deck['nome'];
    if (name is! String || name.trim().isEmpty) throw _invalid(ImportReason.missingName, 'o deck não tem nome');
    final languageName = deck['idioma'];
    final language = DeckLanguage.values.where((l) => l.name == languageName).firstOrNull;
    if (language == null) throw _invalid(ImportReason.unknownLanguage, 'idioma desconhecido: $languageName', '$languageName');

    final rawCards = root['cartoes'];
    if (rawCards is! List) throw _invalid(ImportReason.missingCards, 'falta a lista de cartões');
    final cards = <_ParsedCard>[];
    for (var i = 0; i < rawCards.length; i++) {
      final c = rawCards[i];
      if (c is! Map<String, Object?>) throw _invalid(ImportReason.invalidCard, 'cartão ${i + 1} inválido', '${i + 1}');
      final front = c['frente'];
      final back = c['verso'];
      final reading = c['leitura'];
      // Mesma regra da CARD-02.
      if (front is! String || back is! String || front.trim().isEmpty || back.trim().isEmpty) {
        throw _invalid(ImportReason.cardFieldsEmpty, 'cartão ${i + 1} sem frente ou verso', '${i + 1}');
      }
      if (reading != null && reading is! String) {
        throw _invalid(ImportReason.invalidReading, 'cartão ${i + 1} com leitura inválida', '${i + 1}');
      }
      cards.add(_ParsedCard(front, back, reading as String?));
    }

    final rawReviews = root['revisoes'];
    if (rawReviews is! List) throw _invalid(ImportReason.missingReviews, 'falta a lista de revisões');
    final reviews = <_ParsedReview>[];
    for (var i = 0; i < rawReviews.length; i++) {
      final r = rawReviews[i];
      if (r is! Map<String, Object?>) throw _invalid(ImportReason.invalidReview, 'revisão ${i + 1} inválida', '${i + 1}');
      final card = r['cartao'];
      if (card is! int || card < 0 || card >= cards.length) {
        throw _invalid(ImportReason.reviewCardMissing, 'revisão ${i + 1} aponta para um cartão que não existe', '${i + 1}');
      }
      final Grade? grade;
      if (version == 1) {
        final correct = r['acertou'];
        grade = correct is bool ? (correct ? Grade.good : Grade.again) : null;
      } else {
        grade = gradeFileNames.entries.where((e) => e.value == r['resposta']).firstOrNull?.key;
      }
      if (grade == null) throw _invalid(ImportReason.reviewResultMissing, 'revisão ${i + 1} sem resultado', '${i + 1}');
      final date = r['data'];
      final at = date is String ? DateTime.tryParse(date) : null;
      if (at == null) throw _invalid(ImportReason.reviewDateInvalid, 'revisão ${i + 1} com data inválida', '${i + 1}');
      reviews.add(_ParsedReview(card, grade, at));
    }

    return _ParsedDeck(name.trim(), language, cards, reviews);
  }

  /// O motivo vai em português ([RuleError.reason]) e como [ImportReason] para a tela traduzir.
  static RuleError _invalid(ImportReason why, String reason, [String? detail]) =>
      RuleError.invalidImport(why, reason, detail: detail);
}

class _ParsedDeck {
  _ParsedDeck(this.name, this.language, this.cards, this.reviews);
  final String name;
  final DeckLanguage language;
  final List<_ParsedCard> cards;
  final List<_ParsedReview> reviews;
}

class _ParsedCard {
  _ParsedCard(this.front, this.back, this.reading);
  final String front;
  final String back;
  final String? reading;
}

class _ParsedReview {
  _ParsedReview(this.card, this.grade, this.at);
  final int card;
  final Grade grade;
  final DateTime at;
}
