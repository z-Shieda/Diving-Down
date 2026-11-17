import 'dart:convert';

import 'package:diving_down/data/stt_hearer.dart';
import 'package:diving_down/domain/speech/hearer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// O canal real do speech_to_text 7.5.0
/// (`method_channel_speech_to_text.dart:8-9`).
const channel = MethodChannel('plugin.csdcorp.com/speech_to_text');

/// Um aviso do lado nativo: `textRecognition`, `notifyError` ou `notifyStatus`
/// (`method_channel_speech_to_text.dart:13-16`).
typedef NativeEvent = (String method, String arg);

/// Resultado final do Android com uma entrada por hipótese
/// (`SpeechToTextPlugin.kt:449-476`).
NativeEvent finalResult(List<String> words) => (
      'textRecognition',
      jsonEncode({
        'resultType': 2,
        'alternates': [for (final w in words) {'recognizedWords': w, 'confidence': 0.9}],
      }),
    );

/// Erro como o Android manda (`SpeechToTextPlugin.kt:790-797`).
NativeEvent error(String msg) => ('notifyError', jsonEncode({'errorMsg': msg, 'permanent': true}));

/// Fim de escuta sem resultado nem erro (`SpeechToTextPlugin.kt:419-427`).
const NativeEvent doneNoResult = ('notifyStatus', 'doneNoResult');

/// Simula o lado nativo do Android: grava cada chamada; cada `listen` responde
/// `true` e manda os avisos roteirizados para ele, na ordem.
class NativeStt {
  NativeStt({
    this.initialize = true,
    this.initializeError,
    this.locales = const ['ja_JP:日本語 (日本)', 'en_US:English (United States)'],
    List<List<NativeEvent>>? listens,
  }) : listens = listens ?? [] {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'initialize':
          if (initializeError != null) throw PlatformException(code: initializeError!);
          return initialize;
        case 'locales':
          return locales;
        case 'listen':
          final events = this.listens.isEmpty ? const <NativeEvent>[] : this.listens.removeAt(0);
          Future(() async {
            for (final (method, arg) in events) {
              await nativeEvent(method, arg);
            }
          });
          return true;
        default:
          return true;
      }
    });
  }

  final bool initialize;
  final String? initializeError;
  final List<String> locales;
  final List<List<NativeEvent>> listens;
  final List<MethodCall> calls = [];

  List<String> get methods => [for (final c in calls) c.method];

  List<Map<Object?, Object?>> get listenArgs =>
      [for (final c in calls) if (c.method == 'listen') c.arguments as Map<Object?, Object?>];
}

Future<void> nativeEvent(String method, String arg) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall(method, arg)),
      (_) {},
    );

/// O `SpeechToText` real (um novo por teste) sobre o canal simulado.
SttHearer hearer() => SttHearer(stt: SpeechToText.withMethodChannel(), doneGrace: const Duration(milliseconds: 20));

HearFailureKind? kindOf(HearResult r) => r is HearFailure ? r.kind : null;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  test('FALA-07 ouve em japonês e devolve as alternativas', () async {
    final native = NativeStt(listens: [
      [finalResult(['せんせい', '先生', 'センセイ'])],
    ]);
    final h = hearer();

    final result = await h.hear();

    expect(native.listenArgs, hasLength(1));
    expect(native.listenArgs.single['localeId'], 'ja_JP');
    expect(native.listenArgs.single['onDevice'], true);
    expect(result, isA<Heard>());
    expect((result as Heard).alternatives, ['せんせい', '先生', 'センセイ']);
    expect(h.onlineOnly, false);
  });

  test('FALA-20 silêncio vira sem fala', () async {
    final native = NativeStt(listens: [
      [error('error_no_match')],
      [error('error_speech_timeout')],
      [finalResult([''])],
      [doneNoResult],
    ]);
    final h = hearer();

    expect(kindOf(await h.hear()), HearFailureKind.noSpeech);
    expect(kindOf(await h.hear()), HearFailureKind.noSpeech);
    expect(kindOf(await h.hear()), HearFailureKind.noSpeech);
    expect(kindOf(await h.hear()), HearFailureKind.noSpeech);
    // Silêncio não é falta de idioma: nenhuma escuta repetida online.
    expect([for (final a in native.listenArgs) a['onDevice']], [true, true, true, true]);
  });

  test('FALA-21 sem permissão vira aviso do microfone', () async {
    final native = NativeStt(initialize: false);

    expect(kindOf(await hearer().hear()), HearFailureKind.permissionDenied);
    expect(native.methods, isNot(contains('listen')));
  });

  test('FALA-22 sem japonês vira indisponível', () async {
    // Idioma ausente offline e online.
    var native = NativeStt(listens: [
      [error('error_language_unavailable')],
      [error('error_language_not_supported')],
    ]);
    final h = hearer();
    expect(kindOf(await h.hear()), HearFailureKind.unavailable);
    expect([for (final a in native.listenArgs) a['onDevice']], [true, false]);
    expect(h.onlineOnly, false);

    // Aparelho sem reconhecedor (`SpeechToTextPlugin.kt:537`).
    native = NativeStt(initializeError: 'recognizerNotAvailable');
    expect(kindOf(await hearer().hear()), HearFailureKind.unavailable);
    expect(native.methods, isNot(contains('listen')));
  });

  test('FALA-23 sem modelo offline usa o online', () async {
    final native = NativeStt(listens: [
      [error('error_language_unavailable')],
      [finalResult(['せんせい'])],
      [finalResult(['ねこ'])],
    ]);
    final h = hearer();

    final result = await h.hear();

    expect([for (final a in native.listenArgs) a['onDevice']], [true, false]);
    expect([for (final a in native.listenArgs) a['localeId']], ['ja_JP', 'ja_JP']);
    expect((result as Heard).alternatives, ['せんせい']);
    expect(h.onlineOnly, true);

    // Daí em diante vai direto ao online.
    expect((await h.hear() as Heard).alternatives, ['ねこ']);
    expect([for (final a in native.listenArgs) a['onDevice']], [true, false, false]);

    // Android 13+ pt-BR sem japonês offline: `locales()` lista só os idiomas
    // offline, sem `ja` (`SpeechToTextPlugin.kt:373-386`). Mesmo assim cai
    // para o online e ouve, sem consultar a lista.
    final ptBr = NativeStt(
      locales: const ['pt_BR:Português (Brasil)'],
      listens: [
        [error('error_language_unavailable')],
        [finalResult(['せんせい'])],
      ],
    );
    final h2 = hearer();
    expect((await h2.hear() as Heard).alternatives, ['せんせい']);
    expect([for (final a in ptBr.listenArgs) a['onDevice']], [true, false]);
    expect(h2.onlineOnly, true);
    expect(ptBr.methods, isNot(contains('locales')));
  });

  test('FALA-24 erro de rede vira sem internet', () async {
    NativeStt(listens: [
      [error('error_network')],
      [error('error_network_timeout')],
      [error('error_server_disconnected')],
    ]);
    final h = hearer();

    expect(kindOf(await h.hear()), HearFailureKind.noInternet);
    expect(kindOf(await h.hear()), HearFailureKind.noInternet);
    expect(kindOf(await h.hear()), HearFailureKind.noInternet);
  });

  test('FALA-25 parar interrompe a escuta', () async {
    final native = NativeStt(listens: [[]]);
    final h = hearer();

    final pending = h.hear();
    await pumpEventQueue();
    expect(native.methods, contains('listen'));
    expect(native.methods, isNot(contains('stop')));

    await h.stop();

    expect(native.methods.last, 'stop');
    expect(kindOf(await pending), HearFailureKind.noSpeech);
  });
}
