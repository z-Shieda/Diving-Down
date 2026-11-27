import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/data/jtalk_speaker.dart';
import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/data/linux_hearer.dart';
import 'package:diving_down/data/stt_hearer.dart';
import 'package:diving_down/data/tts_speaker.dart';
import 'package:diving_down/data/win_hearer.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/speech/listening_round.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/app.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_notifier.dart';
import '../support/fake_process_runner.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show on;
import 'speaking_page_test.dart' show KeepOrder;

/// O app montado sem voz nem escuta passadas: cada sistema escolhe as suas.
Future<DivingDownApp> defaultApp(AppDatabase db) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return DivingDownApp(
    db: db,
    locale: LocaleController(prefs, const Locale('pt', 'BR')),
    theme: ThemeController(prefs),
    reading: ReadingSettings(prefs),
    writing: WritingSettings(prefs),
    lastLesson: LastLessonStore(db, prefs),
    reminder: ReminderSettings(prefs),
    notifier: FakeNotifier(),
  );
}

void main() {
  testWidgets('LNX-18 Linux usa o JTalkSpeaker', (tester) async {
    final db = openDb();
    await on(TargetPlatform.linux, () async {
      final app = await defaultApp(db);
      expect(app.speaker, isA<JTalkSpeaker>());
      expect(app.hearer, isA<LinuxHearer>());
    });
    // Android e Windows sem mudança.
    await on(TargetPlatform.android, () async {
      final app = await defaultApp(db);
      expect(app.speaker, isA<TtsSpeaker>());
      expect(app.hearer, isA<SttHearer>());
    });
    await on(TargetPlatform.windows, () async {
      final app = await defaultApp(db);
      expect(app.speaker, isA<TtsSpeaker>());
      expect(app.hearer, isA<WinHearer>());
    });

    // O exercício de ouvir (011) fala cada palavra pelo Open JTalk.
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final cards = [
      await CardService(db).add(deck.id, '先生', 'professor', 'せんせい'),
      await CardService(db).add(deck.id, '水', 'água', 'みず'),
    ];
    final runner = FakeProcessRunner();
    await tester.pumpWidget(SpeechScope(
      speaker: JTalkSpeaker(runner: runner),
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ListeningPage(
          deck: deck,
          round: ListeningRound.start(cards, const {}, random: KeepOrder()),
          reviews: ReviewService(db),
          studyDays: StudyDays(db),
          firstSpoken: false,
          platform: TargetPlatform.linux,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(runner.written.values, ['せんせい']);
    expect(runner.runs.map((r) => r.first), ['/usr/bin/open_jtalk']);
    expect(runner.starts.single.first, '/usr/bin/pw-play');

    // Responde e segue: a segunda palavra também sai pelo Open JTalk (F4).
    final spoken = <String>[runner.written.values.single];
    await tester.tap(find.byKey(const ValueKey('listen-option-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('listen-continue')));
    await tester.pumpAndSettle();
    spoken.add(runner.written.values.single);
    expect(spoken, ['せんせい', 'みず']);
    expect(runner.runs.map((r) => r.first), ['/usr/bin/open_jtalk', '/usr/bin/open_jtalk']);
    expect(runner.starts.map((s) => s.first), ['/usr/bin/pw-play', '/usr/bin/pw-play']);
    await tester.pumpWidget(const SizedBox());
  });
}
