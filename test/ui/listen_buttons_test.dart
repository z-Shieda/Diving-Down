import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/listen_buttons.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';

const _title = 'A voz em japonês não está instalada neste aparelho.';
const _android = 'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
    '⚙ do mecanismo > Instalar dados de voz > Japonês';
const _windows =
    'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês';
const _linux = 'Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic '
    'hts-voice-nitech-jp-atr503-m001';

final _normal = find.byKey(const Key('listen-normal'));
final _slow = find.byKey(const Key('listen-slow'));

Widget _host(FakeSpeaker speaker, Widget child, {Locale locale = const Locale('pt')}) {
  return SpeechScope(
    speaker: speaker,
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  FakeSpeaker speaker, {
  String text = 'ねこ',
  TargetPlatform? platform,
  Locale locale = const Locale('pt'),
}) async {
  await tester.pumpWidget(
    _host(speaker, ListenButtons(text: text, platform: platform), locale: locale),
  );
  await tester.pumpAndSettle();
}

Object _ownerOf(WidgetTester tester) => tester.state(find.byType(ListenButtons));

void main() {
  testWidgets('VOZ-03 botão ouvir pede a fala normal do texto', (tester) async {
    final speaker = FakeSpeaker();
    await _pump(tester, speaker, text: 'ねこ');

    await tester.tap(_normal);
    await tester.pumpAndSettle();

    expect(speaker.calls, [(text: 'ねこ', slow: false, owner: _ownerOf(tester))]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('VOZ-04 ouvir devagar pede a fala lenta', (tester) async {
    final speaker = FakeSpeaker();
    await _pump(tester, speaker, text: 'いぬ');

    await tester.tap(_slow);
    await tester.pumpAndSettle();

    expect(speaker.calls, [(text: 'いぬ', slow: true, owner: _ownerOf(tester))]);
  });

  testWidgets('VOZ-07 nada fala sem toque', (tester) async {
    final speaker = FakeSpeaker();
    await _pump(tester, speaker);

    expect(_normal, findsOneWidget);
    expect(_slow, findsOneWidget);
    expect(speaker.calls, isEmpty);
    expect(speaker.owner, isNull);
  });

  testWidgets('VOZ-11 aviso mostra os passos do sistema certo', (tester) async {
    final speaker = FakeSpeaker()..result = SpeakResult.noJapaneseVoice;

    await _pump(tester, speaker, platform: TargetPlatform.android);
    await tester.tap(_normal);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
        findsOneWidget);
    expect(find.text(_android), findsOneWidget);
    expect(find.text(_windows), findsNothing);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    await _pump(tester, speaker, platform: TargetPlatform.windows);
    await tester.tap(_slow);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
        findsOneWidget);
    expect(find.text(_windows), findsOneWidget);
    expect(find.text(_android), findsNothing);
  });

  testWidgets('VOZ-12 falha da fala mostra aviso e tela segue', (tester) async {
    final speaker = FakeSpeaker()..result = SpeakResult.failed;
    await _pump(tester, speaker, text: 'ねこ', platform: TargetPlatform.android);

    await tester.tap(_normal);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
        findsOneWidget);
    expect(find.text(_android), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    speaker.result = SpeakResult.spoken;
    await tester.tap(_slow);
    await tester.pumpAndSettle();
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('ねこ', false), ('ねこ', true)]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('VOZ-13 dois toques pedem duas falas, a última é a atual', (tester) async {
    final speaker = FakeSpeaker();
    await _pump(tester, speaker, text: 'ねこ');

    await tester.tap(_normal);
    await tester.tap(_slow);
    await tester.pumpAndSettle();

    final owner = _ownerOf(tester);
    expect(speaker.calls, [
      (text: 'ねこ', slow: false, owner: owner),
      (text: 'ねこ', slow: true, owner: owner),
    ]);
    expect(speaker.owner, same(owner));
  });

  testWidgets('VOZ-14 sair da tela para a fala', (tester) async {
    final speaker = FakeSpeaker();
    await _pump(tester, speaker);
    await tester.tap(_normal);
    await tester.pumpAndSettle();
    expect(speaker.owner, same(_ownerOf(tester)));

    await tester.pumpWidget(_host(speaker, const Text('outra tela')));
    await tester.pumpAndSettle();

    expect(speaker.owner, isNull);
    expect(speaker.stops, 1);
  });

  testWidgets('VOZ-14 retirar outros botões não para a fala', (tester) async {
    final speaker = FakeSpeaker();
    Widget both({required bool second}) => _host(
          speaker,
          Column(children: [
            const ListenButtons(key: Key('a'), text: 'ねこ'),
            if (second) const ListenButtons(key: Key('b'), text: 'いぬ'),
          ]),
        );
    await tester.pumpWidget(both(second: true));
    await tester.pumpAndSettle();

    final first = find.byKey(const Key('a'));
    await tester.tap(find.descendant(of: first, matching: _normal));
    await tester.pumpAndSettle();
    final owner = tester.state(first);

    await tester.pumpWidget(both(second: false));
    await tester.pumpAndSettle();

    expect(speaker.owner, same(owner));
    expect(speaker.stops, 0);
  });

  testWidgets('VOZ-15 dicas dos botões em pt e en', (tester) async {
    final speaker = FakeSpeaker();
    String tip(Finder f) => tester.widget<IconButton>(f).tooltip!;

    await _pump(tester, speaker);
    expect((tip(_normal), tip(_slow)), ('Ouvir', 'Ouvir devagar'));

    await _pump(tester, speaker, locale: const Locale('en'));
    expect((tip(_normal), tip(_slow)), ('Listen', 'Listen slowly'));
  });

  testWidgets('EDGE-04 showNoVoiceDialog mostra título e passos de cada sistema', (tester) async {
    for (final (platform, steps, other) in [
      (TargetPlatform.windows, _windows, _android),
      (TargetPlatform.android, _android, _windows),
    ]) {
      await tester.pumpWidget(_host(
        FakeSpeaker(),
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showNoVoiceDialog(context, platform: platform),
            child: const Text('abrir'),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
          findsOneWidget);
      expect(find.text(steps), findsOneWidget);
      expect(find.text(other), findsNothing);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    }
  });

  testWidgets('LNX-14 aviso de voz no Linux mostra o apt install', (tester) async {
    final speaker = FakeSpeaker()..result = SpeakResult.noJapaneseVoice;
    await _pump(tester, speaker, platform: TargetPlatform.linux);

    await tester.tap(_normal);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)), findsOneWidget);
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_linux)), findsOneWidget);
    expect(find.text(_android), findsNothing);
    expect(find.text(_windows), findsNothing);
  });
}
