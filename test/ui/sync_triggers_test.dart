import 'dart:math';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/speech/hearer.dart';
import 'package:diving_down/domain/speech/listening_round.dart';
import 'package:diving_down/domain/speech/speaking_round.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:diving_down/domain/typing/reading_answers.dart';
import 'package:diving_down/domain/typing/typing_round.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/app_sync.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/kana_quiz_page.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:diving_down/ui/hearer_scope.dart';
import 'package:diving_down/ui/studied_scope.dart';
import 'package:diving_down/ui/typing_page.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_auth.dart';
import '../support/fake_cloud_file.dart';
import '../support/fake_hearer.dart';
import '../support/fake_speaker.dart';
import '../support/navigation.dart';
import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'exercise_page_test.dart' as exercise show answerAll, pack, words;
import 'kana_quiz_page_test.dart' as quiz show answer, tapContinue;
import 'kana_quiz_setup_test.dart' show chartOf;
import 'speaking_page_test.dart' show KeepOrder, japaneseDeck, tenWords;
import 'writing_page_test.dart' show strokeAt, tapCandidate;

/// Uma tela de atividade sozinha, com a raiz de mentira que conta os avisos.
Future<void> _pumpAlone(WidgetTester tester, Widget page, VoidCallback onStudied, {FakeHearer? hearer}) async {
  await tester.pumpWidget(StudiedScope(
    onStudied: onStudied,
    child: SpeechScope(
      speaker: FakeSpeaker(),
      child: HearerScope(
        hearer: hearer ?? FakeHearer(),
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('SYNC-01 abrir o app sincroniza', (tester) async {
    final db = openDb();
    final auth = FakeCloudAuth()..signedIn();
    final cloud = FakeCloudFile();
    await SyncStore(db).write('cloud', 'google');
    final controller = SyncController(db, SyncService(db, clouds: [CloudConnection(auth, cloud)]), auths: [auth]);
    final sync = AppSync(controller: controller, auth: auth, clouds: const ['google']);

    await pumpApp(tester, db, sync: sync, startTab: null);
    for (var i = 0; i < 20 && !cloud.calls.contains('create'); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }

    expect(auth.signIns, 0, reason: 'continua conectado sem login (CONN-05)');
    expect(cloud.calls, contains('create'));
    expect(controller.account, 'estudante@gmail.com');
    expect(controller.lastSyncAt, isNotNull);
  });

  testWidgets('SYNC-01 abrir o app desconectado não sincroniza', (tester) async {
    final db = openDb();
    final auth = FakeCloudAuth();
    final cloud = FakeCloudFile();
    final controller = SyncController(db, SyncService(db, clouds: [CloudConnection(auth, cloud)]), auths: [auth]);

    await pumpApp(tester, db,
        sync: AppSync(controller: controller, auth: auth, clouds: const ['google']), startTab: null);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();

    expect(cloud.calls, isEmpty);
    expect(controller.connected, isFalse);
  });

  testWidgets('SYNC-02 revisão, lição e atividades pedem sincronização', (tester) async {
    var requests = 0;
    void studied() => requests++;

    // Fim da revisão: um deck com dois cartões; só a última resposta pede.
    var db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await CardService(db).add(deck.id, '水', 'água', null);
    await CardService(db).add(deck.id, '火', 'fogo', null);
    await pumpApp(tester, db, onStudied: studied);
    await _tap(tester, find.widgetWithText(ListTile, 'Japonês N5'));
    await _tap(tester, find.widgetWithText(TextButton, 'Revisar'));
    for (var i = 0; i < 2; i++) {
      expect(requests, 0, reason: 'revisão, antes da resposta ${i + 1}');
      await _tap(tester, find.text('Mostrar verso'));
      await _tap(tester, find.text('Bom'));
    }
    expect(requests, 1, reason: 'fim da revisão');

    // Quiz de kana: só ao terminar as 10 perguntas.
    requests = 0;
    await tester.pumpWidget(const SizedBox());
    db = openDb();
    await pumpApp(tester, db, onStudied: studied);
    final chart = await chartOf(tester, KanaScript.hiragana);
    Navigator.of(tester.element(find.byType(DecksPage))).push(MaterialPageRoute<void>(
      builder: (_) => KanaQuizPage(db: db, chart: chart, rowIds: const {'あ'}, random: Random(1)),
    ));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      expect(requests, 0);
      await quiz.answer(tester, right: true);
      await quiz.tapContinue(tester);
    }
    expect(requests, 1, reason: 'fim do quiz de kana');

    // Lição concluída: a última resposta do exercício.
    requests = 0;
    await tester.pumpWidget(const SizedBox());
    db = openDb();
    await pumpApp(tester, db,
        loadLessonPack: () async => exercise.pack,
        random: Random(7),
        now: () => DateTime(2026, 11, 11, 9),
        onStudied: studied);
    await tapTab(tester, HomeTab.lessons);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lição 1 - Básico'));
    await tester.pumpAndSettle();
    for (var i = 0; i < exercise.words.length; i++) {
      await tester.tap(find.text('Próxima'));
      await tester.pumpAndSettle();
    }
    expect(requests, 0);
    await exercise.answerAll(tester);
    expect(requests, 1, reason: 'lição concluída');

    // Escrita: dois candidatos escolhidos e um só pedido, ao sair da tela de escrever.
    requests = 0;
    await tester.pumpWidget(const SizedBox());
    db = openDb();
    tester.view.physicalSize = const Size(800, 1000) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await pumpApp(tester, db,
        loadWriting: FakeWritingKit(candidates: (_) => ['日']).load, startTab: HomeTab.writing, onStudied: studied);
    for (var i = 0; i < 2; i++) {
      await strokeAt(tester, TargetPlatform.android);
      await tapCandidate(tester, '日');
    }
    expect(requests, 0, reason: 'escrita, ainda na tela');
    await openTab(tester, HomeTab.home);
    expect(requests, 1, reason: 'escrita, ao sair');
    // Voltar e sair sem escrever nada não pede de novo.
    await openTab(tester, HomeTab.writing);
    await openTab(tester, HomeTab.home);
    expect(requests, 1, reason: 'escrita, sem nada novo');
    tester.view.resetPhysicalSize();

    // Fala: 10 palavras ouvidas e um só pedido, no fim da rodada.
    requests = 0;
    await tester.pumpWidget(const SizedBox());
    db = openDb();
    var (d, cards) = await japaneseDeck(db, tenWords);
    await _pumpAlone(
      tester,
      SpeakingPage(
        deck: d,
        round: SpeakingRound.start(cards, random: KeepOrder()),
        reading: ReadingSettings(await SharedPreferences.getInstance()),
        studyDays: StudyDays(db),
        platform: TargetPlatform.android,
      ),
      studied,
      hearer: FakeHearer([const Heard(['せんせい'])]),
    );
    for (var i = 0; i < tenWords.length; i++) {
      await _tap(tester, find.byKey(const Key('speak-mic')));
      expect(requests, 0, reason: 'fala, palavra ${i + 1}');
      await _tap(tester, find.widgetWithText(FilledButton, 'Próxima'));
    }
    expect(requests, 1, reason: 'fala');

    // Ouvir: 10 respostas e um só pedido, no fim da rodada.
    requests = 0;
    await tester.pumpWidget(const SizedBox());
    db = openDb();
    (d, cards) = await japaneseDeck(db, tenWords);
    await _pumpAlone(
      tester,
      ListeningPage(
        deck: d,
        round: ListeningRound.start(cards, const {}, random: KeepOrder()),
        reviews: ReviewService(db),
        studyDays: StudyDays(db),
        platform: TargetPlatform.android,
      ),
      studied,
    );
    for (final (_, meaning, _) in tenWords) {
      await _tap(tester, find.widgetWithText(OutlinedButton, meaning));
      expect(requests, 0, reason: 'ouvir, $meaning');
      await _tap(tester, find.byKey(const Key('listen-continue')));
    }
    expect(requests, 1, reason: 'ouvir');

    // Digitar: 2 respostas e um só pedido, no fim da rodada.
    requests = 0;
    await tester.pumpWidget(const SizedBox());
    db = openDb();
    (d, cards) = await japaneseDeck(db, [('先生', 'professor', 'せんせい'), ('水', 'água', 'みず')]);
    await _pumpAlone(
      tester,
      TypingPage(
        deck: d,
        round: TypingRound.start(cards, const {}, {
          cards[0].id: ReadingAnswers.forCard(reading: 'せんせい'),
          cards[1].id: ReadingAnswers.forCard(reading: 'みず'),
        }, random: KeepOrder()),
        reviews: ReviewService(db),
        studyDays: StudyDays(db),
      ),
      studied,
    );
    for (final reading in ['せんせい', 'みず']) {
      await tester.enterText(find.byKey(const Key('type-field')), reading);
      await _tap(tester, find.byKey(const Key('type-check')));
      expect(requests, 0, reason: 'digitar, $reading');
      await _tap(tester, find.byKey(const Key('type-continue')));
    }
    expect(requests, 1, reason: 'digitar');
  });
}
