import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/stats/stats_service.dart';
import '../l10n/app_localizations.dart';

/// Gráfico das respostas dos últimos 30 dias: uma barra por dia, o total e o acerto abaixo e,
/// no toque numa barra, o dia dela (STAT-04 a STAT-06, STAT-12, STAT-14).
class StatsChart extends StatefulWidget {
  const StatsChart({super.key, required this.days});

  /// De hoje-29 a hoje, na ordem das barras.
  final List<DayAnswers> days;

  /// Altura da barra do dia com mais respostas.
  static const height = 120.0;

  @override
  State<StatsChart> createState() => _StatsChartState();
}

class _StatsChartState extends State<StatsChart> {
  int? _selected;

  @override
  void didUpdateWidget(StatsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Outro deck, outros números: a barra tocada deixa de valer.
    if (oldWidget.days != widget.days) _selected = null;
  }

  String _accuracy(AppLocalizations l, int? percent) => l.statsAccuracy(percent == null ? '—' : '$percent%');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = widget.days;
    final most = days.fold(0, (m, d) => d.total > m ? d.total : m);
    final sum = Answers.sum(days);
    final selected = _selected;
    final muted = TextStyle(color: scheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: StatsChart.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < days.length; i++)
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('stats-bar-$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selected = i),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        // STAT-04: altura proporcional às respostas do dia; dia sem respostas, vazia.
                        child: Container(
                          key: ValueKey('stats-bar-fill-$i'),
                          height: most == 0 ? 0 : StatsChart.height * days[i].total / most,
                          decoration: BoxDecoration(
                            color: i == selected ? scheme.secondary : scheme.primary,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outline),
        const SizedBox(height: 8),
        // STAT-05: total dos 30 dias e acerto sem "De novo".
        Row(
          children: [
            Text(l.statsAnswers(sum.total), key: const ValueKey('stats-total')),
            const SizedBox(width: 16),
            Text(_accuracy(l, sum.percent), key: const ValueKey('stats-accuracy')),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: 4),
          // STAT-06, STAT-14: o dia tocado; sem respostas, sem porcentagem.
          Text(
            [
              DateFormat.MMMMd(Localizations.localeOf(context).toString()).format(days[selected].day),
              l.statsAnswers(days[selected].total),
              if (days[selected].percent != null) _accuracy(l, days[selected].percent),
            ].join(' · '),
            key: const ValueKey('stats-day'),
            style: muted,
          ),
        ],
      ],
    );
  }
}
