import 'package:diving_down/domain/stats/stats_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/stats_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final today = DateTime(2026, 11, 20);

/// 30 dias de hoje-29 a hoje; [answers] dá (respostas, acertos) por distância de hoje.
List<DayAnswers> thirtyDays(Map<int, (int, int)> answers) => [
      for (var i = 29; i >= 0; i--)
        DayAnswers(
          day: DateTime(today.year, today.month, today.day - i),
          total: answers[i]?.$1 ?? 0,
          correct: answers[i]?.$2 ?? 0,
        ),
    ];

Future<void> pumpChart(WidgetTester tester, List<DayAnswers> days) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: StatsChart(days: days))),
  ));
  await tester.pumpAndSettle();
}

Finder bar(int i) => find.byKey(ValueKey('stats-bar-$i'));

double fill(WidgetTester tester, int i) => tester.getSize(find.byKey(ValueKey('stats-bar-fill-$i'))).height;

String? shown(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data;

void main() {
  testWidgets('STAT-04 30 barras proporcionais às respostas', (tester) async {
    // Hoje 10 respostas, hoje-29 5, hoje-10 2; os outros dias sem respostas.
    await pumpChart(tester, thirtyDays({0: (10, 8), 29: (5, 5), 10: (2, 1)}));

    expect(find.byKey(const ValueKey('stats-bar-29')), findsOneWidget);
    expect(find.byKey(const ValueKey('stats-bar-30')), findsNothing);
    expect(find.byWidgetPredicate((w) => w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('stats-bar-fill-')), findsNWidgets(30));

    // A primeira barra é hoje-29 e a última é hoje, da esquerda para a direita.
    expect(tester.getTopLeft(bar(0)).dx, lessThan(tester.getTopLeft(bar(29)).dx));
    expect(fill(tester, 29), StatsChart.height);
    expect(fill(tester, 0), StatsChart.height / 2);
    expect(fill(tester, 19), StatsChart.height / 5);
    for (final i in [1, 5, 18, 20, 28]) {
      expect(fill(tester, i), 0, reason: 'dia $i sem respostas');
    }
    await tester.tap(bar(29));
    await tester.pump();
    expect(shown(tester, 'stats-day'), startsWith('20 de novembro'));
    await tester.tap(bar(0));
    await tester.pump();
    expect(shown(tester, 'stats-day'), startsWith('22 de outubro'));
  });

  testWidgets('STAT-05 total e acerto dos 30 dias', (tester) async {
    // 4 + 2 + 1 = 7 respostas, 3 + 1 + 1 = 5 sem "De novo": 71,4% → 71%.
    await pumpChart(tester, thirtyDays({0: (4, 3), 3: (2, 1), 29: (1, 1)}));
    expect(shown(tester, 'stats-total'), '7 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: 71%');

    // 2 de 3: 66,7% arredonda para 67%.
    await pumpChart(tester, thirtyDays({5: (3, 2)}));
    expect(shown(tester, 'stats-total'), '3 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: 67%');
  });

  testWidgets('STAT-06 toque na barra mostra o dia', (tester) async {
    await pumpChart(tester, thirtyDays({2: (4, 3), 0: (1, 0)}));
    expect(find.byKey(const ValueKey('stats-day')), findsNothing);

    await tester.tap(bar(27));
    await tester.pump();
    expect(shown(tester, 'stats-day'), '18 de novembro · 4 respostas · Acerto: 75%');

    await tester.tap(bar(29));
    await tester.pump();
    expect(shown(tester, 'stats-day'), '20 de novembro · 1 resposta · Acerto: 0%');
  });

  testWidgets('STAT-14 dia vazio sem porcentagem', (tester) async {
    await pumpChart(tester, thirtyDays({0: (4, 4)}));

    expect(fill(tester, 26), 0);
    await tester.tap(bar(26));
    await tester.pump();
    expect(shown(tester, 'stats-day'), '17 de novembro · 0 respostas');
    // A única porcentagem na tela é o acerto dos 30 dias.
    expect(find.textContaining('%'), findsOneWidget);
    expect(shown(tester, 'stats-accuracy'), 'Acerto: 100%');
  });

  testWidgets('T17 sem respostas 30 barras vazias e travessão', (tester) async {
    await pumpChart(tester, thirtyDays({}));
    for (var i = 0; i < 30; i++) {
      expect(fill(tester, i), 0, reason: 'barra $i');
    }
    expect(shown(tester, 'stats-total'), '0 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: —');
  });
}
