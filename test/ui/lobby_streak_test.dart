import 'package:diving_down/domain/stats/streak.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/lobby_streak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const keep = 'Estude hoje para manter a sequência';

/// O cartão sozinho, em [locale], com a sequência [streak]; devolve quantos toques chegaram.
Future<List<int>> pumpStreak(WidgetTester tester, Streak streak, {Locale locale = const Locale('pt')}) async {
  final taps = <int>[];
  await tester.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: LobbyStreak(streak: streak, onOpen: () => taps.add(1))),
  ));
  await tester.pumpAndSettle();
  return taps;
}

void main() {
  testWidgets('T15 cartão mostra a sequência e o recorde com o texto exato', (tester) async {
    await pumpStreak(tester, const Streak(current: 3, best: 7, studiedToday: true));
    expect(find.text('3 dias seguidos'), findsOneWidget);
    expect(find.text('Recorde: 7 dias'), findsOneWidget);

    await pumpStreak(tester, const Streak(current: 1, best: 1, studiedToday: true));
    expect(find.text('1 dia seguido'), findsOneWidget);
    expect(find.text('Recorde: 1 dia'), findsOneWidget);

    await pumpStreak(tester, const Streak(current: 2, best: 4, studiedToday: true), locale: const Locale('en'));
    expect(find.text('2 days in a row'), findsOneWidget);
    expect(find.text('Best: 4 days'), findsOneWidget);
  });

  testWidgets('T15 aviso de manter aparece sem estudo hoje e com sequência', (tester) async {
    // Estudou até ontem, hoje ainda não: o aviso aparece.
    await pumpStreak(tester, const Streak(current: 3, best: 3, studiedToday: false));
    expect(find.text(keep), findsOneWidget);

    // Já estudou hoje: sem aviso.
    await pumpStreak(tester, const Streak(current: 4, best: 4, studiedToday: true));
    expect(find.text(keep), findsNothing);

    // Sem sequência a manter: sem aviso.
    await pumpStreak(tester, const Streak(current: 0, best: 5, studiedToday: false));
    expect(find.text('0 dias seguidos'), findsOneWidget);
    expect(find.text(keep), findsNothing);
  });

  testWidgets('T15 toque no cartão chama onOpen', (tester) async {
    final taps = await pumpStreak(tester, const Streak(current: 2, best: 2, studiedToday: true));
    await tester.tap(find.text('2 dias seguidos'));
    expect(taps, hasLength(1));
  });
}
