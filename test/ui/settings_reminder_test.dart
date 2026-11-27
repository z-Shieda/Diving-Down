import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_notifier.dart';
import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show on;

final now = DateTime(2026, 11, 20, 10);

final reminderSwitch = find.byKey(const ValueKey('reminder-switch'));
final reminderTime = find.byKey(const ValueKey('reminder-time'));
const denied = 'Sem permissão de notificação. Libere nas configurações do Android.';

bool switchOn(WidgetTester tester) => tester.widget<SwitchListTile>(reminderSwitch).value;

/// O horário mostrado ao lado de "Horário".
String? shownTime(WidgetTester tester) =>
    tester.widget<Text>(find.descendant(of: reminderTime, matching: find.byType(Text)).last).data;

/// Abre as Configurações do app no Android e rola até o lembrete.
Future<void> openReminder(WidgetTester tester, FakeNotifier notifier) async {
  await pumpApp(tester, openDb(), startTab: null, now: () => now, notifier: notifier);
  await openSettings(tester);
  await tester.scrollUntilVisible(reminderTime, 100, scrollable: find.byType(Scrollable).last);
  await tester.pumpAndSettle();
}

Future<void> tapSwitch(WidgetTester tester) async {
  await tester.tap(reminderSwitch);
  await tester.pumpAndSettle();
}

/// Os horários que a configuração gravada no aparelho mostra numa abertura nova.
Future<ReminderSettings> saved() async => ReminderSettings(await SharedPreferences.getInstance());

/// 30 avisos às [hour]:[minute], um por dia, a partir de [first].
List<DateTime> daily(DateTime first, int count) =>
    [for (var i = 0; i < count; i++) DateTime(first.year, first.month, first.day + i, first.hour, first.minute)];

void main() {
  setUp(resetPrefs);

  testWidgets('LEMB-01 Android mostra lembrete desligado às 20:00', (tester) async {
    await on(TargetPlatform.android, () async {
      await openReminder(tester, FakeNotifier());

      expect(find.descendant(of: reminderSwitch, matching: find.text('Lembrete diário')), findsOneWidget);
      expect(switchOn(tester), isFalse);
      expect(find.descendant(of: reminderTime, matching: find.text('Horário')), findsOneWidget);
      expect(shownTime(tester), '20:00');
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-02 Windows sem lembrete', (tester) async {
    await on(TargetPlatform.windows, () async {
      await pumpApp(tester, openDb(), startTab: null, now: () => now, notifier: FakeNotifier());
      await openSettings(tester);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(find.text('Lembrete diário'), findsNothing);
      expect(reminderSwitch, findsNothing);
      expect(reminderTime, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LNX-07 Linux sem lembrete diário', (tester) async {
    await on(TargetPlatform.linux, () async {
      await pumpApp(tester, openDb(), startTab: null, now: () => now, notifier: FakeNotifier());
      await openSettings(tester);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(find.text('Lembrete diário'), findsNothing);
      expect(reminderSwitch, findsNothing);
      expect(reminderTime, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-03 ligar pede permissão e agenda', (tester) async {
    await on(TargetPlatform.android, () async {
      final notifier = FakeNotifier(grant: true);
      await openReminder(tester, notifier);
      expect(notifier.permissionRequests, 0);

      await tapSwitch(tester);

      expect(notifier.permissionRequests, 1);
      expect(switchOn(tester), isTrue);
      // Hoje às 20:00 ainda não chegou e hoje não foi estudado: 30 avisos a partir de hoje.
      expect(notifier.scheduled, daily(DateTime(2026, 11, 20, 20), 30));
      expect(notifier.title, 'Diving Down');
      expect(notifier.body, 'Você ainda não estudou japonês hoje.');
      expect((await saved()).enabled, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-04 permissão negada desliga e avisa', (tester) async {
    await on(TargetPlatform.android, () async {
      final notifier = FakeNotifier(grant: false);
      await openReminder(tester, notifier);

      await tapSwitch(tester);

      expect(notifier.permissionRequests, 1);
      expect(switchOn(tester), isFalse);
      expect(find.text(denied), findsOneWidget);
      expect(notifier.scheduled, isEmpty);
      expect((await saved()).enabled, isFalse);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-05 novo horário reagenda', (tester) async {
    await on(TargetPlatform.android, () async {
      final notifier = FakeNotifier();
      await openReminder(tester, notifier);
      await tapSwitch(tester);
      expect(notifier.scheduled.first, DateTime(2026, 11, 20, 20));

      // Escolhe 21:15 no seletor de horário, digitando (a hora digitada fica na tarde, como 20:00).
      await tester.tap(reminderTime);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '9');
      await tester.enterText(find.byType(TextField).at(1), '15');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(shownTime(tester), '21:15');
      // Os 30 avisos trocados: todos às 21:15, a partir de hoje, nenhum às 20:00.
      expect(notifier.scheduled, daily(DateTime(2026, 11, 20, 21, 15), 30));
      final settings = await saved();
      expect((settings.time.hour, settings.time.minute), (21, 15));
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-06 desligar cancela os avisos', (tester) async {
    await on(TargetPlatform.android, () async {
      final notifier = FakeNotifier();
      await openReminder(tester, notifier);
      await tapSwitch(tester);
      expect(notifier.scheduled, hasLength(30));
      final cancelsBefore = notifier.cancels;

      await tapSwitch(tester);

      expect(switchOn(tester), isFalse);
      expect(notifier.cancels, cancelsBefore + 1);
      expect(notifier.scheduled, isEmpty);
      expect((await saved()).enabled, isFalse);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
