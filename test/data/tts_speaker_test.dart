import 'dart:io';

import 'package:diving_down/data/tts_speaker.dart';
import 'package:diving_down/domain/speech/speaker.dart';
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

/// Velocidade efetiva do sistema para um valor de `setSpeechRate`, como o
/// plugin converte: Android `rate * 2` (`FlutterTtsPlugin.kt:394`), Windows
/// `rate + 0.5` (`flutter_tts_plugin.cpp:145`); 1.0 é a fala normal.
double effectiveRate(TargetPlatform platform, double rate) =>
    platform == TargetPlatform.android ? rate * 2 : rate + 0.5;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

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

  test('VOZ-10 fala sem pedido à internet', () {
    final files = [
      ...Directory('lib/domain/speech').listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
      File('lib/data/tts_speaker.dart'),
    ];
    expect(files.length, greaterThanOrEqualTo(3));
    final network = RegExp(r"package:(http|dio|web_socket_channel|grpc)/|dart:io|HttpClient|WebSocket|Socket\b");
    for (final f in files) {
      expect(network.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });
}
