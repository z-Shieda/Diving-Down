import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('T11 primeira vez desligado e 20:00', () async {
    SharedPreferences.setMockInitialValues({});

    final settings = ReminderSettings(await SharedPreferences.getInstance());

    expect(settings.enabled, isFalse);
    expect(settings.time, const TimeOfDay(hour: 20, minute: 0));
  });

  test('LEMB-11 configuração do lembrete persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ReminderSettings(await SharedPreferences.getInstance());
    var notified = 0;
    first.addListener(() => notified++);

    await first.setEnabled(true);
    await first.setTime(const TimeOfDay(hour: 7, minute: 45));
    expect(first.enabled, isTrue);
    expect(first.time, const TimeOfDay(hour: 7, minute: 45));
    expect(notified, 2);

    // Reabrir o app: uma instância nova lê as mesmas preferências.
    final reopened = ReminderSettings(await SharedPreferences.getInstance());
    expect(reopened.enabled, isTrue);
    expect(reopened.time, const TimeOfDay(hour: 7, minute: 45));

    await reopened.setEnabled(false);
    await reopened.setTime(const TimeOfDay(hour: 0, minute: 5));
    final again = ReminderSettings(await SharedPreferences.getInstance());
    expect(again.enabled, isFalse);
    expect(again.time, const TimeOfDay(hour: 0, minute: 5));
  });
}
