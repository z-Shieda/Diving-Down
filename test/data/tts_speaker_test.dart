import 'dart:io';

import 'package:diving_down/data/tts_speaker.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/listen_buttons.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O canal real do flutter_tts 4.2.5 (`lib/flutter_tts.dart:330`).
const channel = MethodChannel('flutter_tts');

const japanese = {'name': 'Microsoft Haruka', 'locale': 'ja-JP'};
const english = {'name': 'Microsoft Zira', 'locale': 'en-US'};

/// Simula o lado nativo: grava cada chamada e responde como o plugin.
class NativeTts {
  NativeTts({this.voices = const [english, japanese], this.voicesError = false, this.speakReply = 1, this.speakError = false}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'getVoices':
          if (voicesError) throw PlatformException(code: 'no-engine');
          return voices;
        case 'speak':
          if (speakError) throw PlatformException(code: 'speak');
          return speakReply;
        default:
          return 1;
      }
    });
  }

  final List<Object?>? voices;
  final bool voicesError;
  final int speakReply;
  final bool speakError;
  final List<MethodCall> calls = [];

  List<String> get methods => [for (final c in calls) c.method];

  List<Object?> argsOf(String method) => [for (final c in calls) if (c.method == method) c.arguments];
}

/// O lado nativo avisa o Dart pelo mesmo canal, como `invokeMethod` do plugin
/// (`FlutterTtsPlugin.kt:196`: `speak.onError` quando a síntese falha).
Future<void> nativeEvent(String method, [Object? arguments]) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall(method, arguments)),
      (_) {},
    );

/// Velocidade efetiva do sistema para um valor de `setSpeechRate`, como o
/// plugin converte: Android `rate * 2` (`FlutterTtsPlugin.kt:394`), Windows
/// `rate + 0.5` (`flutter_tts_plugin.cpp:145`); 1.0 é a fala normal.
double effectiveRate(TargetPlatform platform, double rate) =>
    platform == TargetPlatform.android ? rate * 2 : rate + 0.5;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  /// Botões de ouvir com o `TtsSpeaker` real sobre o canal simulado.
  Future<void> pumpListen(WidgetTester tester, String text, TargetPlatform platform) async {
    await tester.pumpWidget(SpeechScope(
      speaker: TtsSpeaker(rates: SpeechRates.forPlatform(platform)),
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListenButtons(text: text, platform: platform)),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('VOZ-03 ouvir fala com a voz japonesa na velocidade normal', (tester) async {
    for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
      final native = NativeTts(voices: [
        english,
        {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP', 'network_required': '0'},
      ]);
      await pumpListen(tester, 'ねこ', platform);
      await tester.tap(find.byKey(const Key('listen-normal')));
      await tester.pumpAndSettle();

      expect(native.argsOf('setVoice'), [
        {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP'},
      ], reason: '$platform');
      expect(native.argsOf('speak'), ['ねこ'], reason: '$platform');
      final rates = native.argsOf('setSpeechRate').cast<double>();
      expect(rates, hasLength(1), reason: '$platform');
      expect(effectiveRate(platform, rates.single), 1.0, reason: '$platform');
      expect(find.byType(AlertDialog), findsNothing, reason: '$platform');
    }
  });

  testWidgets('VOZ-11 sem voz japonesa mostra aviso com passos', (tester) async {
    const title = 'A voz em japonês não está instalada neste aparelho.';
    const steps = {
      TargetPlatform.android: 'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
          '⚙ do mecanismo > Instalar dados de voz > Japonês',
      TargetPlatform.windows:
          'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês',
    };
    for (final platform in steps.keys) {
      final native = NativeTts(voices: [english]);
      await pumpListen(tester, 'ねこ', platform);
      await tester.tap(find.byKey(const Key('listen-normal')));
      await tester.pumpAndSettle();

      expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(title)), findsOneWidget,
          reason: '$platform');
      for (final e in steps.entries) {
        expect(find.text(e.value), e.key == platform ? findsOneWidget : findsNothing, reason: '$platform');
      }
      // Sem som: nada chega ao mecanismo de fala.
      expect(native.methods, isNot(contains('speak')), reason: '$platform');
      expect(native.methods, isNot(contains('setVoice')), reason: '$platform');

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing, reason: '$platform');
    }
  });

  test('VOZ-03 voz ja-JP é escolhida e fala o texto', () async {
    final native = NativeTts();
    final result = await TtsSpeaker(rates: SpeechRates.windows).speak('ねこ', slow: false);

    expect(result, SpeakResult.spoken);
    expect(native.argsOf('setVoice'), [japanese]);
    expect(native.argsOf('speak'), ['ねこ']);
    expect(native.argsOf('setSpeechRate'), [0.5]);
    expect(effectiveRate(TargetPlatform.windows, 0.5), 1.0);
  });

  test('VOZ-03 locale ja_JP também vale', () async {
    const androidVoice = {'name': 'ja-jp-x-htm-local', 'locale': 'ja_JP', 'network_required': '0'};
    final native = NativeTts(voices: [english, androidVoice]);
    final result = await TtsSpeaker(rates: SpeechRates.android).speak('いぬ', slow: false);

    expect(result, SpeakResult.spoken);
    expect(native.argsOf('setVoice'), [
      {'name': 'ja-jp-x-htm-local', 'locale': 'ja_JP'},
    ]);
    expect(native.argsOf('speak'), ['いぬ']);
  });

  test('VOZ-11 sem voz japonesa não fala', () async {
    final native = NativeTts(voices: [english]);
    final result = await TtsSpeaker().speak('ねこ', slow: false);

    expect(result, SpeakResult.noJapaneseVoice);
    expect(native.methods, isNot(contains('speak')));
    expect(native.methods, isNot(contains('setVoice')));
  });

  test('VOZ-11 getVoices que lança ou volta nulo conta como sem voz', () async {
    final failing = NativeTts(voicesError: true);
    expect(await TtsSpeaker().speak('ねこ', slow: false), SpeakResult.noJapaneseVoice);
    expect(failing.methods, isNot(contains('speak')));

    // Android sem mecanismo de voz: getVoices devolve null (FlutterTtsPlugin.kt:564).
    final empty = NativeTts(voices: null);
    expect(await TtsSpeaker().speak('ねこ', slow: false), SpeakResult.noJapaneseVoice);
    expect(empty.methods, isNot(contains('speak')));
  });

  test('VOZ-12 speak que devolve 0 ou lança falha', () async {
    NativeTts(speakReply: 0);
    expect(await TtsSpeaker().speak('ねこ', slow: false), SpeakResult.failed);

    NativeTts(speakError: true);
    expect(await TtsSpeaker().speak('ねこ', slow: false), SpeakResult.failed);
  });

  test('VOZ-13 nova fala para a anterior', () async {
    final native = NativeTts();
    final speaker = TtsSpeaker();
    await speaker.speak('いぬ', slow: false);
    await speaker.speak('ねこ', slow: false);

    final speaks = [for (var i = 0; i < native.calls.length; i++) if (native.methods[i] == 'speak') i];
    expect(native.argsOf('speak'), ['いぬ', 'ねこ']);
    // Entre o começo da primeira fala e a segunda há um stop; antes da primeira também.
    expect(native.methods.sublist(0, speaks[0]), contains('stop'));
    expect(native.methods.sublist(speaks[0] + 1, speaks[1]), contains('stop'));
  });

  test('VOZ-04 devagar usa metade da velocidade normal', () async {
    for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
      final native = NativeTts();
      final speaker = TtsSpeaker(rates: SpeechRates.forPlatform(platform));
      await speaker.speak('ねこ', slow: false);
      await speaker.speak('ねこ', slow: true);

      final rates = native.argsOf('setSpeechRate').cast<double>();
      expect(rates, hasLength(2), reason: '$platform');
      expect(effectiveRate(platform, rates[0]), 1.0, reason: '$platform');
      expect(effectiveRate(platform, rates[1]), 0.5, reason: '$platform');
    }
  });

  test('VOZ-10 voz japonesa que exige rede não é escolhida', () async {
    const network = {'name': 'ja-jp-x-htm-network', 'locale': 'ja-JP', 'network_required': '1'};
    const local = {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP', 'network_required': '0'};
    expect(findJapaneseVoice([network, local]), {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP'});

    final native = NativeTts(voices: [network]);
    expect(await TtsSpeaker(rates: SpeechRates.android).speak('ねこ', slow: false), SpeakResult.noJapaneseVoice);
    expect(native.methods, isNot(contains('speak')));
  });

  test('VOZ-25 voz japonesa sem dados instalados conta como sem voz', () async {
    // Android: `features` é o conjunto do `Voice` unido por tab (FlutterTtsPlugin.kt:624);
    // sem os dados, ele tem `notInstalled` (TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED).
    const missing = {
      'name': 'ja-jp-x-jad-local',
      'locale': 'ja-JP',
      'network_required': '0',
      'features': 'networkTimeoutMs\tnotInstalled\tnetworkRetriesCount',
    };
    final native = NativeTts(voices: [english, missing]);
    expect(await TtsSpeaker(rates: SpeechRates.android).speak('ねこ', slow: false), SpeakResult.noJapaneseVoice);
    expect(native.methods, isNot(contains('speak')));
    expect(native.methods, isNot(contains('setVoice')));

    const installed = {
      'name': 'ja-jp-x-htm-local',
      'locale': 'ja-JP',
      'network_required': '0',
      'features': 'networkTimeoutMs\tnetworkRetriesCount',
    };
    expect(findJapaneseVoice([missing, installed]), {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP'});
  });

  testWidgets('VOZ-26 erro de síntese depois do início mostra aviso', (tester) async {
    const title = 'A voz em japonês não está instalada neste aparelho.';
    final native = NativeTts();
    final speaker = TtsSpeaker(rates: SpeechRates.android);
    await tester.pumpWidget(SpeechScope(
      speaker: speaker,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: ListenButtons(text: 'にち', platform: TargetPlatform.android)),
      ),
    ));
    final listen = find.byKey(const Key('listen-normal'));

    // `speak` aceita (devolve 1) e só depois o mecanismo informa o erro.
    await tester.tap(listen);
    await tester.pumpAndSettle();
    expect(native.argsOf('speak'), ['にち']);
    expect(find.text(title), findsNothing);

    await nativeEvent('speak.onError', 'Error from TextToSpeech (speak) - -4');
    await tester.pumpAndSettle();
    expect(find.text(title), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    // Fala parada (sair da tela, VOZ-14) não vira aviso, nem se um erro chegar depois.
    await tester.tap(listen);
    await tester.pumpAndSettle();
    await speaker.stopIfOwner(tester.state(find.byType(ListenButtons)));
    await nativeEvent('speak.onError', 'Error from TextToSpeech (speak) - -4');
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    // Um toque novo (VOZ-13) fala de novo, sem aviso.
    await tester.tap(listen);
    await tester.pumpAndSettle();
    expect(native.argsOf('speak'), ['にち', 'にち', 'にち']);
    expect(find.byType(AlertDialog), findsNothing);
  });

  test('VOZ-10 fala sem pedido à internet', () async {
    // Voz que exige rede nunca é escolhida: com só ela, nada fala; com uma local, a local.
    const network = {'name': 'ja-jp-x-htm-network', 'locale': 'ja-JP', 'network_required': '1'};
    const local = {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP', 'network_required': '0'};
    final onlyNetwork = NativeTts(voices: [english, network]);
    expect(await TtsSpeaker(rates: SpeechRates.android).speak('ねこ', slow: false), SpeakResult.noJapaneseVoice);
    expect(onlyNetwork.methods, isNot(contains('speak')));
    expect(onlyNetwork.methods, isNot(contains('setVoice')));

    final both = NativeTts(voices: [network, local]);
    expect(await TtsSpeaker(rates: SpeechRates.android).speak('ねこ', slow: false), SpeakResult.spoken);
    expect(both.argsOf('setVoice'), [
      {'name': 'ja-jp-x-htm-local', 'locale': 'ja-JP'},
    ]);

    // E o código da fala não abre conexão nenhuma.
    final files = [
      ...Directory('lib/domain/speech').listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
      File('lib/data/tts_speaker.dart'),
    ];
    expect(files.length, greaterThanOrEqualTo(3));
    final netCode = RegExp(r"package:(http|dio|web_socket_channel|grpc)/|dart:io|HttpClient|WebSocket|Socket\b");
    for (final f in files) {
      expect(netCode.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });
}
