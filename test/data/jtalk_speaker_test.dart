import 'dart:async';

import 'package:diving_down/data/database.dart' show DeckLanguage;
import 'package:diving_down/data/jtalk_speaker.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/domain/speech/speech_text.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/listen_buttons.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_process_runner.dart';

const dic = '/var/lib/mecab/dic/open-jtalk/naist-jdic';
const voice = '/usr/share/hts-voice/nitech-jp-atr503-m001/nitech_jp_atr503_m001.htsvoice';
const txt = '/tmp/diving_down/fala.txt';
const wav = '/tmp/diving_down/fala.wav';
const noVoiceTitle = 'A voz em japonês não está instalada neste aparelho.';
const aptSteps = 'Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic '
    'hts-voice-nitech-jp-atr503-m001';

/// A chamada do `open_jtalk` para a velocidade [rate].
List<String> jtalkArgs(String rate) => ['/usr/bin/open_jtalk', '-x', dic, '-m', voice, '-r', rate, '-ow', wav, txt];

/// Botões de ouvir do Linux com o `JTalkSpeaker` sobre o [runner] falso.
Future<void> pumpListen(WidgetTester tester, FakeProcessRunner runner, String text) async {
  await tester.pumpWidget(SpeechScope(
    speaker: JTalkSpeaker(runner: runner),
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: ListenButtons(text: text, platform: TargetPlatform.linux)),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> tapListen(WidgetTester tester, {bool slow = false}) async {
  await tester.tap(find.byKey(Key(slow ? 'listen-slow' : 'listen-normal')));
  await tester.pumpAndSettle();
}

Finder inDialog(String text) => find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

void main() {
  testWidgets('LNX-10 Ouvir chama o Open JTalk na velocidade normal', (tester) async {
    final runner = FakeProcessRunner();
    await pumpListen(tester, runner, 'ねこ');
    await tapListen(tester);

    expect(runner.written, {txt: 'ねこ'});
    expect(runner.runs, [jtalkArgs('1.0')]);
    expect(runner.starts, [['/usr/bin/pw-play', wav]]);
    expect(find.byType(AlertDialog), findsNothing);

    // Tocadores na ordem: pw-play, depois paplay, depois aplay -q.
    for (final (players, expected) in [
      ({'paplay', 'aplay'}, ['/usr/bin/paplay', wav]),
      ({'aplay'}, ['/usr/bin/aplay', '-q', wav]),
    ]) {
      final partial = FakeProcessRunner()..programs.removeWhere((name, _) => name != 'open_jtalk' && !players.contains(name));
      expect(await JTalkSpeaker(runner: partial).speak('ねこ', slow: false), SpeakResult.spoken);
      expect(partial.starts, [expected], reason: '$players');
    }
  });

  testWidgets('LNX-11 Ouvir devagar usa -r 0.5', (tester) async {
    final runner = FakeProcessRunner();
    await pumpListen(tester, runner, 'いぬ');
    await tapListen(tester, slow: true);

    expect(runner.written, {txt: 'いぬ'});
    expect(runner.runs, [jtalkArgs('0.5')]);
    expect(runner.starts, [['/usr/bin/pw-play', wav]]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  test('LNX-12 fala nova para a anterior', () async {
    final runner = FakeProcessRunner();
    final speaker = JTalkSpeaker(runner: runner);
    var failures = 0;
    expect(await speaker.speak('いぬ', slow: false, onFailure: () => failures++), SpeakResult.spoken);
    expect(await speaker.speak('ねこ', slow: false, onFailure: () => failures++), SpeakResult.spoken);
    await pumpEventQueue();

    expect(runner.events, [
      'run /usr/bin/open_jtalk',
      'start /usr/bin/pw-play',
      'kill #0',
      'run /usr/bin/open_jtalk',
      'start /usr/bin/pw-play',
    ]);
    expect(runner.processes[0].killed, isTrue);
    expect(runner.processes[1].killed, isFalse);
    // O tocador morto por nós não conta como falha.
    expect(failures, 0);

    // Fala nova durante a síntese da anterior (F1): espera o open_jtalk anterior
    // terminar antes de gravar os mesmos arquivos, e só a nova toca.
    final busy = FakeProcessRunner();
    final during = JTalkSpeaker(runner: busy);
    final pending = Completer<int>();
    busy.pendingRun = pending;
    final first = during.speak('いぬ', slow: false);
    await pumpEventQueue();
    final second = during.speak('ねこ', slow: false);
    await pumpEventQueue();
    expect(busy.runs, hasLength(1), reason: 'a segunda síntese esperou a primeira');
    expect(busy.written[txt], 'いぬ');
    pending.complete(0);
    expect(await first, SpeakResult.spoken);
    expect(await second, SpeakResult.spoken);
    expect(busy.events, ['run /usr/bin/open_jtalk', 'run /usr/bin/open_jtalk', 'start /usr/bin/pw-play']);
    expect(busy.written[txt], 'ねこ');
  });

  test('LNX-13 stop mata o tocador em curso', () async {
    final runner = FakeProcessRunner();
    final speaker = JTalkSpeaker(runner: runner);
    final owner = Object();
    var failures = 0;
    await speaker.speak('ねこ', slow: false, owner: owner, onFailure: () => failures++);

    // Outro dono não para a fala; o dono, ao sair da tela, para.
    await speaker.stopIfOwner(Object());
    expect(runner.processes.single.killed, isFalse);
    await speaker.stopIfOwner(owner);
    await pumpEventQueue();
    expect(runner.processes.single.killed, isTrue);
    expect(failures, 0);

    // Parar durante a síntese: o tocador nem começa.
    final pending = Completer<int>();
    runner.pendingRun = pending;
    final speaking = speaker.speak('いぬ', slow: false, owner: owner);
    await pumpEventQueue();
    await speaker.stopIfOwner(owner);
    pending.complete(0);
    await speaking;
    expect(runner.starts, hasLength(1));

    // Parar enquanto o tocador inicia (F2): o tocador que chega é morto.
    final starting = Completer<void>();
    runner.pendingStart = starting;
    final late = speaker.speak('みず', slow: false, owner: owner);
    await pumpEventQueue();
    expect(runner.starts, hasLength(2));
    await speaker.stopIfOwner(owner);
    starting.complete();
    expect(await late, SpeakResult.spoken);
    await pumpEventQueue();
    expect(runner.processes.last.killed, isTrue);
    expect(failures, 0);
  });

  testWidgets('LNX-14 falta do Open JTalk vira sem voz japonesa', (tester) async {
    final missing = <String, FakeProcessRunner>{
      'open_jtalk': FakeProcessRunner()..programs.remove('open_jtalk'),
      'naist-jdic': FakeProcessRunner()..files.remove(dic),
      'nitech_jp_atr503_m001': FakeProcessRunner()..files.remove(voice),
    };
    for (final MapEntry(key: what, value: runner) in missing.entries) {
      expect(await JTalkSpeaker(runner: runner).speak('ねこ', slow: false), SpeakResult.noJapaneseVoice,
          reason: what);
      expect(runner.runs, isEmpty, reason: what);
      expect(runner.starts, isEmpty, reason: what);
    }

    // Fora do PATH, o programa em /usr/bin vale.
    final usrBin = FakeProcessRunner()
      ..programs.remove('open_jtalk')
      ..files.add('/usr/bin/open_jtalk');
    expect(await JTalkSpeaker(runner: usrBin).speak('ねこ', slow: false), SpeakResult.spoken);
    expect(usrBin.runs.single.first, '/usr/bin/open_jtalk');

    // O aviso mostra o comando do apt install.
    await pumpListen(tester, FakeProcessRunner()..files.remove(voice), 'ねこ');
    await tapListen(tester);
    expect(inDialog(noVoiceTitle), findsOneWidget);
    expect(inDialog(aptSteps), findsOneWidget);
  });

  testWidgets('LNX-15 sem tocador ou erro do Open JTalk vira falha', (tester) async {
    final noPlayer = FakeProcessRunner()..programs.removeWhere((name, _) => name != 'open_jtalk');
    expect(await JTalkSpeaker(runner: noPlayer).speak('ねこ', slow: false), SpeakResult.failed);
    expect(noPlayer.starts, isEmpty);

    final jtalkError = FakeProcessRunner()..runExit = 1;
    expect(await JTalkSpeaker(runner: jtalkError).speak('ねこ', slow: false), SpeakResult.failed);
    expect(jtalkError.starts, isEmpty);

    // Na tela, a falha mostra o aviso da voz (VOZ-26).
    await pumpListen(tester, FakeProcessRunner()..runExit = 1, 'ねこ');
    await tapListen(tester);
    expect(inDialog(noVoiceTitle), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Tocador que sai com erro sem ser parado avisa depois do início.
    final runner = FakeProcessRunner();
    await pumpListen(tester, runner, 'にち');
    await tapListen(tester);
    expect(find.byType(AlertDialog), findsNothing);
    runner.processes.single.finish(1);
    await tester.pumpAndSettle();
    expect(inDialog(noVoiceTitle), findsOneWidget);
  });

  test('LNX-16 Open JTalk instalado depois fala no pedido seguinte', () async {
    final runner = FakeProcessRunner(programs: {'pw-play': '/usr/bin/pw-play'}, files: {});
    final speaker = JTalkSpeaker(runner: runner);
    expect(await speaker.speak('ねこ', slow: false), SpeakResult.noJapaneseVoice);

    // O usuário roda o apt install com o app aberto.
    runner.programs['open_jtalk'] = '/usr/bin/open_jtalk';
    runner.files.addAll(FakeProcessRunner.allFiles);

    expect(await speaker.speak('ねこ', slow: false), SpeakResult.spoken);
    expect(runner.runs, [jtalkArgs('1.0')]);
    expect(runner.starts, [['/usr/bin/pw-play', wav]]);
  });

  test('LNX-17 voz do Linux só chama open_jtalk e o tocador', () async {
    final runner = FakeProcessRunner();
    final speaker = JTalkSpeaker(runner: runner);
    await speaker.speak('ねこ', slow: false);
    await speaker.speak('いぬ', slow: true);
    await speaker.stop();

    final calls = [...runner.runs, ...runner.starts];
    expect({for (final call in calls) call.first}, {'/usr/bin/open_jtalk', '/usr/bin/pw-play'});
    // Nenhum argumento é endereço de rede: só os arquivos locais.
    for (final call in calls) {
      expect(call.where((a) => a.contains('://')), isEmpty);
    }
  });

  test('LNX-40 texto em branco não chama o Open JTalk vazio', () async {
    // A leitura só de espaços vira a frente antes de chegar ao speaker (F1 da 009).
    final text = SpeechText.forCard(language: DeckLanguage.ja, front: '先生', reading: '  ');
    expect(text, '先生');

    final runner = FakeProcessRunner();
    final speaker = JTalkSpeaker(runner: runner);
    await speaker.speak(text!, slow: false);
    expect(runner.written, {txt: '先生'});

    // Texto em branco que chegue ao speaker não vai ao open_jtalk.
    final blank = FakeProcessRunner();
    expect(await JTalkSpeaker(runner: blank).speak('  ', slow: false), SpeakResult.spoken);
    expect(blank.written, isEmpty);
    expect(blank.runs, isEmpty);
    expect(blank.starts, isEmpty);
  });

  test('LNX-41 erro ao gravar o texto vira falha', () async {
    final runner = FakeProcessRunner()..writeFails = true;
    expect(await JTalkSpeaker(runner: runner).speak('ねこ', slow: false), SpeakResult.failed);
    expect(runner.runs, isEmpty);
    expect(runner.starts, isEmpty);
  });

  test('LNX-43 quebra de linha vira 、 antes do Open JTalk', () async {
    for (final (input, expected) in [
      ('ねこ\nいぬ', 'ねこ、いぬ'),
      ('\nねこ', 'ねこ'),
      ('ねこ\r\n\r\nいぬ\n', 'ねこ、いぬ'),
      (' ねこ \n いぬ ', 'ねこ、いぬ'),
    ]) {
      final runner = FakeProcessRunner();
      expect(await JTalkSpeaker(runner: runner).speak(input, slow: false), SpeakResult.spoken);
      expect(runner.written, {txt: expected}, reason: input);
      expect(runner.runs, [jtalkArgs('1.0')], reason: input);
    }
    // Só quebras de linha: nada a falar, o open_jtalk não roda.
    final blank = FakeProcessRunner();
    expect(await JTalkSpeaker(runner: blank).speak('\n\r\n', slow: false), SpeakResult.spoken);
    expect(blank.runs, isEmpty);
  });
}
