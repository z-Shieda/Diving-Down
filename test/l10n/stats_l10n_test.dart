import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SEQ-10 plural de dias em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(pt.streakDays(1), '1 dia seguido');
    expect(pt.streakDays(2), '2 dias seguidos');
    expect(pt.streakDays(0), '0 dias seguidos');
    expect(pt.streakBest(1), 'Recorde: 1 dia');
    expect(pt.streakBest(5), 'Recorde: 5 dias');
    expect(pt.streakBest(0), 'Recorde: 0 dias');

    expect(en.streakDays(1), '1 day in a row');
    expect(en.streakDays(2), '2 days in a row');
    expect(en.streakDays(0), '0 days in a row');
    expect(en.streakBest(1), 'Best: 1 day');
    expect(en.streakBest(5), 'Best: 5 days');
    expect(en.streakBest(0), 'Best: 0 days');
  });

  test('T14 textos da 012 em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor.
    final texts = <(String, String, String)>[
      ('streakKeep', pt.streakKeep, en.streakKeep),
      ('statsTitle', pt.statsTitle, en.statsTitle),
      ('statsAllDecks', pt.statsAllDecks, en.statsAllDecks),
      ('statsLast30Days', pt.statsLast30Days, en.statsLast30Days),
      ('statsAnswers(0)', pt.statsAnswers(0), en.statsAnswers(0)),
      ('statsAnswers(1)', pt.statsAnswers(1), en.statsAnswers(1)),
      ('statsAnswers(12)', pt.statsAnswers(12), en.statsAnswers(12)),
      ('statsAccuracy', pt.statsAccuracy('87%'), en.statsAccuracy('87%')),
      ('statsCardStates', pt.statsCardStates, en.statsCardStates),
      ('statsNew', pt.statsNew, en.statsNew),
      ('statsLearning', pt.statsLearning, en.statsLearning),
      ('statsMature', pt.statsMature, en.statsMature),
      ('statsNext7Days', pt.statsNext7Days, en.statsNext7Days),
      ('reminderTitle', pt.reminderTitle, en.reminderTitle),
      ('reminderTime', pt.reminderTime, en.reminderTime),
      ('reminderDenied', pt.reminderDenied, en.reminderDenied),
      ('reminderNotificationBody', pt.reminderNotificationBody, en.reminderNotificationBody),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      ('streakKeep', 'Estude hoje para manter a sequência'),
      ('statsTitle', 'Estatísticas'),
      ('statsAllDecks', 'Todos os decks'),
      ('statsLast30Days', 'Últimos 30 dias'),
      ('statsAnswers(0)', '0 respostas'),
      ('statsAnswers(1)', '1 resposta'),
      ('statsAnswers(12)', '12 respostas'),
      ('statsAccuracy', 'Acerto: 87%'),
      ('statsCardStates', 'Estado dos cartões'),
      ('statsNew', 'Novos'),
      ('statsLearning', 'Aprendendo'),
      ('statsMature', 'Maduros'),
      ('statsNext7Days', 'Próximos 7 dias'),
      ('reminderTitle', 'Lembrete diário'),
      ('reminderTime', 'Horário'),
      ('reminderDenied', 'Sem permissão de notificação. Libere nas configurações do Android.'),
      ('reminderNotificationBody', 'Você ainda não estudou japonês hoje.'),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      ('streakKeep', 'Study today to keep your streak'),
      ('statsTitle', 'Statistics'),
      ('statsAllDecks', 'All decks'),
      ('statsLast30Days', 'Last 30 days'),
      ('statsAnswers(0)', '0 answers'),
      ('statsAnswers(1)', '1 answer'),
      ('statsAnswers(12)', '12 answers'),
      ('statsAccuracy', 'Accuracy: 87%'),
      ('statsCardStates', 'Card states'),
      ('statsNew', 'New'),
      ('statsLearning', 'Learning'),
      ('statsMature', 'Mature'),
      ('statsNext7Days', 'Next 7 days'),
      ('reminderTitle', 'Daily reminder'),
      ('reminderTime', 'Time'),
      ('reminderDenied', 'No notification permission. Allow it in Android settings.'),
      ('reminderNotificationBody', "You haven't studied Japanese today yet."),
    ]);
    for (final t in texts) {
      expect(t.$2, isNot(t.$3), reason: t.$1);
    }
    // O título da notificação é o nome do app nas duas línguas (LEMB-07).
    expect(pt.appTitle, 'Diving Down');
    expect(en.appTitle, 'Diving Down');
  });
}
