import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/deck_service.dart';
import '../domain/review_service.dart';
import '../domain/lessons/romaji.dart';
import '../domain/review_session.dart';
import '../domain/speech/speech_text.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'listen_buttons.dart';
import 'settings_page.dart';
import 'studied_scope.dart';

/// VOZ-06: os kanji do deck Kanji básicos do catálogo, pelo caractere. Outros
/// decks: vazio, sem ler o catálogo.
Future<Map<String, KanjiEntry>> catalogKanjiOf(Deck deck, CatalogLoader loadCatalog) async {
  if (deck.catalogId != 'kanji-basicos') return const {};
  final catalog = await loadCatalog();
  final kanji = catalog.decks.firstWhere((d) => d.id == 'kanji-basicos').kanji;
  return {for (final k in kanji) k.kanji: k};
}

/// Texto falado do cartão (VOZ-05, VOZ-06, VOZ-08, VOZ-09), ou `null` sem botões.
String? cardSpeech(Deck deck, Card card, Map<String, KanjiEntry> kanji) => SpeechText.forCard(
      language: deck.language,
      front: card.front,
      reading: card.reading,
      kanji: kanji[card.front],
    );

/// Sessão de revisão: frente, verso, as quatro respostas e o placar no fim
/// (ANS-01 a ANS-05, REV-07). A fila é da [ReviewSession]; cada resposta é gravada
/// pela [ReviewService] no momento do toque.
class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.db,
    required this.session,
    required this.reading,
    this.practice = false,
    this.now = DateTime.now,
    this.loadCatalog = loadBundledCatalog,
  });

  final AppDatabase db;
  final ReviewSession session;

  /// READ-01, READ-02, READ-06: o que a leitura em kana mostra.
  final ReadingSettings reading;

  /// Treino livre: as respostas são gravadas com a marca de treino (DAY-06).
  final bool practice;
  final DateTime Function() now;

  /// Catálogo para a fala dos kanji do catálogo (VOZ-06).
  final CatalogLoader loadCatalog;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final _reviews = ReviewService(widget.db, now: widget.now);
  bool _revealed = false;

  /// READ-03 na revisão: a leitura escondida aparece depois de tocar.
  bool _readingRevealed = false;
  bool _saving = false;

  /// Deck dos cartões e os kanji do catálogo; nulos até a leitura terminar.
  Deck? _deck;
  Map<String, KanjiEntry>? _kanji;

  @override
  void initState() {
    super.initState();
    _loadSpeech();
  }

  Future<void> _loadSpeech() async {
    final card = widget.session.current;
    if (card == null) return;
    final deck = (await DeckService(widget.db).list()).firstWhere((d) => d.id == card.deckId);
    final kanji = await catalogKanjiOf(deck, widget.loadCatalog);
    if (!mounted) return;
    setState(() {
      _deck = deck;
      _kanji = kanji;
    });
  }

  Future<void> _answer(Grade grade) async {
    final card = widget.session.current!;
    setState(() => _saving = true);
    await _reviews.record(card.id, grade, practice: widget.practice);
    if (!mounted) return;
    setState(() {
      widget.session.answer(grade);
      _revealed = false;
      _readingRevealed = false;
      _saving = false;
    });
    // SYNC-02: fim da revisão.
    if (widget.session.finished) StudiedScope.notify(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = widget.session;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.review)),
      // KANJI-03: o verso do kanji pode passar da altura da tela; o cartão rola.
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: session.finished ? _finished(l, text) : _card(l, text, session.current!),
        ),
      ),
    );
  }

  Widget _finished(AppLocalizations l, TextTheme text) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.sessionFinished, style: text.headlineSmall),
          const SizedBox(height: 16),
          Text(l.score(widget.session.correctCount, widget.session.wrongCount),
              style: text.titleLarge),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.done)),
        ],
      );

  Widget _card(AppLocalizations l, TextTheme text, Card card) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(card.front, style: text.displaySmall, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          if (!_revealed)
            FilledButton(
              onPressed: () => setState(() => _revealed = true),
              child: Text(l.showBack),
            )
          else ...[
            if (card.reading != null) _reading(l, text, card.reading!),
            if (_speech(card) case final speech?) ListenButtons(key: ValueKey(card.id), text: speech),
            Text(card.back, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _saving ? null : () => _answer(Grade.again),
                  child: Text(l.gradeAgain),
                ),
                for (final (grade, label) in [
                  (Grade.hard, l.gradeHard),
                  (Grade.good, l.gradeGood),
                  (Grade.easy, l.gradeEasy),
                ])
                  FilledButton(
                    onPressed: _saving ? null : () => _answer(grade),
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ],
      );

  /// VOZ-01, VOZ-02: os botões só aparecem com a resposta à mostra.
  String? _speech(Card card) {
    final deck = _deck, kanji = _kanji;
    if (deck == null || kanji == null) return null;
    return cardSpeech(deck, card, kanji);
  }

  /// READ-06: leitura só em kana ganha o romaji; "Mostrar kana" e "Mostrar romaji"
  /// escondem, e tocar revela. Leitura com outras letras aparece como está.
  Widget _reading(AppLocalizations l, TextTheme text, String reading) {
    if (!Romaji.isKana(reading)) return Text(reading, style: text.titleMedium);
    return ListenableBuilder(
      listenable: widget.reading,
      builder: (context, _) {
        final showKana = widget.reading.showKana || _readingRevealed;
        final showRomaji = widget.reading.romajiVisible || _readingRevealed;
        final hidden = !showKana || !showRomaji;
        return InkWell(
          key: const ValueKey('review-reading'),
          onTap: hidden ? () => setState(() => _readingRevealed = true) : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showKana) Text(reading, style: text.titleMedium),
              if (showRomaji) Text(Romaji.fromKana(reading), style: text.bodyLarge),
              if (hidden) Text(l.lessonTapToReveal, style: text.bodySmall),
            ],
          ),
        );
      },
    );
  }
}
