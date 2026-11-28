import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database.dart' hide StudyDays;
import '../domain/deck_service.dart';
import '../domain/stats/stats_service.dart';
import '../domain/stats/streak.dart';
import '../domain/stats/study_days.dart';
import '../l10n/app_localizations.dart';
import 'data_revision.dart';
import 'stats_chart.dart';

/// Os números da tela para o deck escolhido.
class _Numbers {
  const _Numbers({
    required this.decks,
    required this.deckId,
    required this.streak,
    required this.days,
    required this.states,
    required this.byDeck,
    required this.forecast,
  });

  final List<Deck> decks;
  final int? deckId;
  final Streak streak;
  final List<DayAnswers> days;
  final CardStates states;
  final Map<int, CardStates>? byDeck;
  final List<int> forecast;
}

/// Tela de estatísticas, aberta pelo cartão da sequência no Início (SEQ-09): seletor de deck,
/// sequência, gráfico de 30 dias, estado dos cartões e próximos 7 dias (STAT-01 a STAT-09, STAT-15).
class StatsPage extends StatefulWidget {
  StatsPage({super.key, required this.db, this.now = DateTime.now, ValueNotifier<int?>? deck})
    : deck = deck ?? ValueNotifier(null);

  final AppDatabase db;
  final DateTime Function() now;

  /// O deck escolhido no seletor (nulo = "Todos os decks"), lembrado entre aberturas da tela.
  final ValueNotifier<int?> deck;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> with ReloadOnSync {
  @override
  void reloadData() => _load(widget.deck.value);

  late final _stats = StatsService(widget.db, now: widget.now);
  late final _studyDays = StudyDays(widget.db, now: widget.now);
  _Numbers? _numbers;

  @override
  void initState() {
    super.initState();
    _load(widget.deck.value);
  }

  Future<void> _load(int? chosen) async {
    final decks = await DeckService(widget.db).list();
    // STAT-15: o deck escolhido foi apagado, volta para "Todos os decks".
    final deckId = decks.any((d) => d.id == chosen) ? chosen : null;
    widget.deck.value = deckId;
    final numbers = _Numbers(
      decks: decks,
      deckId: deckId,
      // STAT-03: a sequência é sempre de todos os estudos.
      streak: await _studyDays.streak(),
      days: await _stats.last30Days(deckId: deckId),
      states: await _stats.cardStates(deckId: deckId),
      byDeck: deckId == null ? await _stats.cardStatesByDeck() : null,
      forecast: await _stats.forecast(deckId: deckId),
    );
    if (mounted) setState(() => _numbers = numbers);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final numbers = _numbers;
    return Scaffold(
      appBar: AppBar(title: Text(l.statsTitle)),
      body: numbers == null
          ? const Center(child: CircularProgressIndicator())
          // Tela curta: tudo montado de uma vez, rolando quando não cabe.
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _sections(context, numbers)),
            ),
    );
  }

  List<Widget> _sections(BuildContext context, _Numbers numbers) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final title = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold);
    final locale = Localizations.localeOf(context).toString();
    final today = StudyDays.dayOf(widget.now());

    Widget states(CardStates s, String prefix) => Row(
      children: [
        for (final (label, count, key) in [
          (l.statsNew, s.fresh, 'new'),
          (l.statsLearning, s.learning, 'learning'),
          (l.statsMature, s.mature, 'mature'),
        ])
          Expanded(
            child: Column(
              children: [
                Text('$count', key: ValueKey('$prefix-$key'), style: theme.textTheme.titleLarge),
                Text(label, style: muted),
              ],
            ),
          ),
      ],
    );

    return [
      // STAT-01: "Todos os decks" primeiro, depois cada deck pelo nome.
      DropdownButton<int?>(
        key: const ValueKey('stats-deck'),
        isExpanded: true,
        value: numbers.deckId,
        items: [
          DropdownMenuItem(value: null, child: Text(l.statsAllDecks)),
          for (final d in numbers.decks) DropdownMenuItem(value: d.id, child: Text(d.name)),
        ],
        // STAT-02: o deck escolhido filtra o gráfico, os estados e os próximos 7 dias.
        onChanged: (id) => _load(id),
      ),
      const SizedBox(height: 16),
      // STAT-03: a sequência e o recorde do Início.
      Row(
        children: [
          Icon(Icons.local_fire_department_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(l.streakDays(numbers.streak.current), key: const ValueKey('stats-streak'), style: title),
          ),
          Text(l.streakBest(numbers.streak.best), key: const ValueKey('stats-best'), style: muted),
        ],
      ),
      const SizedBox(height: 24),
      Text(l.statsLast30Days, style: title),
      const SizedBox(height: 12),
      StatsChart(days: numbers.days),
      const SizedBox(height: 24),
      Text(l.statsCardStates, style: title),
      const SizedBox(height: 12),
      states(numbers.states, 'stats-states'),
      // STAT-08: em "Todos os decks", os estados de cada deck.
      if (numbers.byDeck case final byDeck?)
        for (final d in numbers.decks)
          if (byDeck[d.id] case final s?)
            Padding(
              key: ValueKey('stats-deck-${d.id}'),
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name, style: muted),
                  states(s, 'stats-deck-${d.id}'),
                ],
              ),
            ),
      const SizedBox(height: 24),
      Text(l.statsNext7Days, style: title),
      const SizedBox(height: 12),
      // STAT-09: de hoje a hoje+6; os atrasados contam em hoje.
      Row(
        children: [
          for (var i = 0; i < numbers.forecast.length; i++)
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${numbers.forecast[i]}',
                    key: ValueKey('stats-forecast-$i'),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    i == 0
                        ? l.lobbyToday
                        : DateFormat.E(locale).format(DateTime(today.year, today.month, today.day + i)),
                    style: muted.merge(theme.textTheme.bodySmall),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
        ],
      ),
    ];
  }
}
