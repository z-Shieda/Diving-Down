import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/stats/reminder_sync.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_notifier.dart';

void main() {
  late AppDatabase db;
  late ReminderSettings settings;
  late FakeNotifier notifier;
  late ReminderSync sync;

  // Segunda-feira, 10:00, antes do horário padrão (20:00).
  final now = DateTime(2026, 11, 23, 10);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    SharedPreferences.setMockInitialValues({});
    settings = ReminderSettings(await SharedPreferences.getInstance());
    notifier = FakeNotifier();
    sync = ReminderSync(
      config: settings,
      studyDays: StudyDays(db, now: () => now),
      notifier: notifier,
      now: () => now,
    );
  });

  test('T13 desligado cancela os avisos agendados', () async {
    notifier.scheduled = [DateTime(2026, 11, 23, 20)];

    await sync.refresh();

    expect(notifier.cancels, 1);
    expect(notifier.scheduled, isEmpty);
  });

  test('T13 ligado agenda 30 avisos a partir de hoje com título e texto', () async {
    await settings.setEnabled(true);

    await sync.refresh();

    expect(notifier.scheduled, [
      for (var i = 0; i < 30; i++) DateTime(2026, 11, 23 + i, 20),
    ]);
    expect(notifier.scheduled.last, DateTime(2026, 12, 22, 20));
    expect(notifier.title, 'Diving Down');
    expect(notifier.body, 'Você ainda não estudou japonês hoje.');
    expect(notifier.cancels, 0);
  });

  test('T13 com estudo hoje o primeiro aviso é amanhã', () async {
    await settings.setEnabled(true);
    await StudyDays(db).mark(DateTime(2026, 11, 23, 8));

    await sync.refresh();

    expect(notifier.scheduled, [
      for (var i = 1; i < 30; i++) DateTime(2026, 11, 23 + i, 20),
    ]);
  });

  test('T13 horário novo troca os horários agendados', () async {
    await settings.setEnabled(true);
    await sync.refresh();

    await settings.setTime(const TimeOfDay(hour: 21, minute: 30));
    await sync.refresh();

    // Troca, não soma: só os 30 horários novos.
    expect(notifier.scheduled, [
      for (var i = 0; i < 30; i++) DateTime(2026, 11, 23 + i, 21, 30),
    ]);
  });

  test('T13 textos passados pela tela vão para a notificação', () async {
    await settings.setEnabled(true);
    sync
      ..title = 'Diving Down'
      ..body = "You haven't studied Japanese today.";

    await sync.refresh();

    expect(notifier.body, "You haven't studied Japanese today.");
  });

  test('T13 notificações que falham não derrubam o refresh', () async {
    notifier.error = StateError('plugin');

    await expectLater(sync.refresh(), completes);
    await settings.setEnabled(true);
    await expectLater(sync.refresh(), completes);
    expect(notifier.scheduled, isEmpty);
  });
}
