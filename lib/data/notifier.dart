import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Notificações do sistema para o lembrete diário (LEMB-03, LEMB-07, LEMB-09); falsa nos testes.
abstract class Notifier {
  /// Pede a permissão de notificação; `true` quando concedida.
  Future<bool> requestPermission();

  /// Troca os avisos agendados pelos [times], todos com [title] e [body].
  Future<void> replaceAll(List<DateTime> times, {required String title, required String body});

  /// Cancela todos os avisos agendados.
  Future<void> cancelAll();

  /// O app abriu pelo toque numa notificação.
  Future<bool> launchedFromNotification();

  /// Um toque numa notificação com o app já aberto, em primeiro ou segundo plano (LEMB-09).
  Stream<void> get taps;
}

/// [Notifier] com `flutter_local_notifications`. O lembrete é só do Android (LEMB-02):
/// nos outros sistemas nada é agendado e a permissão volta negada.
class LocalNotifier implements Notifier {
  LocalNotifier({FlutterLocalNotificationsPlugin? plugin, this.platform})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Sistema em que o app roda; padrão `defaultTargetPlatform`.
  final TargetPlatform? platform;
  Future<void>? _ready;
  final _taps = StreamController<void>.broadcast();

  bool get _android => (platform ?? defaultTargetPlatform) == TargetPlatform.android;

  /// Canal do lembrete (Android 8+).
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails('daily_reminder', 'Diving Down'),
  );

  Future<void> _init() => _ready ??= _initialize();

  Future<void> _initialize() async {
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Fuso não identificado: `tz.local` fica em UTC; o instante de cada aviso não muda.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (_) => _taps.add(null),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (!_android) return false;
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replaceAll(List<DateTime> times, {required String title, required String body}) async {
    if (!_android) return;
    await _init();
    await _plugin.cancelAll();
    for (var i = 0; i < times.length; i++) {
      // Aviso inexato: pode atrasar alguns minutos, sem a permissão de alarme exato.
      await _plugin.zonedSchedule(
        id: i,
        scheduledDate: tz.TZDateTime.from(times[i], tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_android) return;
    await _init();
    await _plugin.cancelAll();
  }

  @override
  Future<bool> launchedFromNotification() async {
    if (!_android) return false;
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }

  @override
  Stream<void> get taps => _taps.stream;
}
