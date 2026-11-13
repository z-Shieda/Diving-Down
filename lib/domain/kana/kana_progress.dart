import 'package:drift/drift.dart';

import '../../data/database.dart';
import 'kana_chart.dart';
import 'kana_status.dart';

/// Contagem de uma barra: Aprendidos, Aprendendo e o total do trecho (PROG-02).
class KanaCounts {
  const KanaCounts({required this.learned, required this.learning, required this.total});

  final int learned;
  final int learning;
  final int total;
}

/// Estados de um alfabeto pelas duas fontes, prontos para a tela.
class KanaProgress {
  KanaProgress({
    required this.chart,
    required this.deck,
    required Map<String, KanaStatus> review,
    required Map<String, KanaStatus> quiz,
  })  : _review = review,
        _quiz = quiz;

  final KanaChart chart;

  /// Deck do catálogo do alfabeto; nulo quando não foi adicionado ou foi apagado.
  final Deck? deck;
  final Map<String, KanaStatus> _review;
  final Map<String, KanaStatus> _quiz;

  KanaStatus statusOf(String kana, KanaSource source) {
    final review = _review[kana] ?? KanaStatus.newKana;
    final quiz = _quiz[kana] ?? KanaStatus.newKana;
    return switch (source) {
      KanaSource.review => review,
      KanaSource.quiz => quiz,
      KanaSource.combined => KanaStatusRules.combine(review, quiz),
    };
  }

  /// Contagem do alfabeto ou de [group]. Na fonte revisão os extras ficam fora (PROG-04).
  KanaCounts count(KanaSource source, {KanaGroup? group}) {
    final items = chart.items.where((i) =>
        (group == null || i.group == group) && !(source == KanaSource.review && i.group == KanaGroup.extra));
    var learned = 0, learning = 0, total = 0;
    for (final item in items) {
      total++;
      switch (statusOf(item.kana, source)) {
        case KanaStatus.learned:
          learned++;
        case KanaStatus.learning:
          learning++;
        case KanaStatus.newKana:
          break;
      }
    }
    return KanaCounts(learned: learned, learning: learning, total: total);
  }
}

/// Lê do banco o progresso de um alfabeto (STATE-08 a STATE-10).
class KanaProgressService {
  KanaProgressService(this._db);

  final AppDatabase _db;

  Future<KanaProgress> load(KanaChart chart) async {
    final kana = [for (final i in chart.items) i.kana];

    final deck = await (_db.select(_db.decks)
          ..where((d) => d.catalogId.equals(chart.script.catalogId))
          ..orderBy([(d) => OrderingTerm(expression: d.id)])
          ..limit(1))
        .getSingleOrNull();

    final review = <String, KanaStatus>{};
    if (deck != null) {
      final cards = await (_db.select(_db.cards)
            ..where((c) => c.deckId.equals(deck.id) & c.front.isIn(kana))
            ..orderBy([(c) => OrderingTerm(expression: c.id)]))
          .get();
      final reviews = cards.isEmpty
          ? const <Review>[]
          : await (_db.select(_db.reviews)..where((r) => r.cardId.isIn([for (final c in cards) c.id]))).get();
      final byCard = <int, List<Review>>{};
      for (final r in reviews) {
        byCard.putIfAbsent(r.cardId, () => []).add(r);
      }
      for (final c in cards) {
        review.putIfAbsent(c.front, () => KanaStatusRules.fromReviews(byCard[c.id] ?? const []));
      }
    }

    final attempts = await (_db.select(_db.kanaQuizAttempts)..where((a) => a.kana.isIn(kana))).get();
    final byKana = <String, List<KanaQuizAttempt>>{};
    for (final a in attempts) {
      byKana.putIfAbsent(a.kana, () => []).add(a);
    }
    final quiz = {for (final e in byKana.entries) e.key: KanaStatusRules.fromQuiz(e.value)};

    return KanaProgress(chart: chart, deck: deck, review: review, quiz: quiz);
  }
}
