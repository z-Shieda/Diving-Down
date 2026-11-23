import '../../data/notifier.dart';
import 'reminder_plan.dart';
import 'study_days.dart';

/// Ligado/desligado e horário do lembrete, como as configurações guardam (LEMB-01, LEMB-11).
abstract interface class ReminderConfig {
  bool get enabled;
  int get hour;
  int get minute;
}

/// Agenda ou cancela os avisos do lembrete conforme a configuração e o estudo de hoje
/// (LEMB-03, LEMB-05 a LEMB-08).
class ReminderSync {
  ReminderSync({
    required this.config,
    required this.studyDays,
    required this.notifier,
    DateTime Function()? now,
    this.title = defaultTitle,
    this.body = defaultBody,
  }) : _now = now ?? DateTime.now;

  /// Textos da notificação (LEMB-07); a tela troca pelos da língua da interface.
  static const defaultTitle = 'Diving Down';
  static const defaultBody = 'Você ainda não estudou japonês hoje.';

  final ReminderConfig config;
  final StudyDays studyDays;
  final Notifier notifier;
  final DateTime Function() _now;
  String title;
  String body;

  /// Desligado: cancela os avisos. Ligado: troca os avisos pelos dos próximos 30 dias, sem o de
  /// hoje quando hoje já foi estudado. Erro das notificações não sobe: o app segue.
  Future<void> refresh() async {
    try {
      if (!config.enabled) {
        await notifier.cancelAll();
        return;
      }
      final times = ReminderPlan.fireTimes(
        now: _now(),
        hour: config.hour,
        minute: config.minute,
        studiedToday: await studyDays.studiedToday(),
      );
      await notifier.replaceAll(times, title: title, body: body);
    } catch (_) {
      // Plugin falhou: o lembrete pode não aparecer, a tela não cai.
    }
  }
}
