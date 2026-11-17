import 'dart:async';

import 'package:diving_down/data/win_hearer.dart';
import 'package:diving_down/domain/speech/hearer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O canal próprio do runner do Windows (design.md, "WinHearer + canal nativo").
const channel = MethodChannel('diving_down/speech_recognition');

/// Simula o runner: grava cada chamada; `hear` devolve [reply] ou lança o
/// erro com [errorCode]; com [hold], `hear` só volta quando ele completar.
class NativeWin {
  NativeWin({this.reply, this.errorCode, this.hold}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'stop') {
        if (hold != null && !hold!.isCompleted) hold!.completeError(PlatformException(code: 'no_speech'));
        return null;
      }
      if (hold != null) return hold!.future;
      if (errorCode != null) throw PlatformException(code: errorCode!);
      return reply;
    });
  }

  final Object? reply;
  final String? errorCode;
  final Completer<Object?>? hold;
  final List<String> calls = [];
}

HearFailureKind? kindOf(HearResult r) => r is HearFailure ? r.kind : null;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  test('FALA-07 Windows ouve em japonês e devolve as alternativas', () async {
    final native = NativeWin(reply: {
      'alternatives': ['せんせい', '先生'],
    });
    final h = WinHearer();

    final result = await h.hear();

    expect(native.calls, ['hear']);
    expect((result as Heard).alternatives, ['せんせい', '先生']);
    expect(h.onlineOnly, false);
  });

  test('FALA-20 Windows silêncio vira sem fala', () async {
    NativeWin(errorCode: 'no_speech');
    expect(kindOf(await WinHearer().hear()), HearFailureKind.noSpeech);

    NativeWin(reply: {'alternatives': <String>[]});
    expect(kindOf(await WinHearer().hear()), HearFailureKind.noSpeech);

    NativeWin(reply: {
      'alternatives': ['', ' '],
    });
    expect(kindOf(await WinHearer().hear()), HearFailureKind.noSpeech);
  });

  test('FALA-21 Windows sem microfone vira aviso', () async {
    NativeWin(errorCode: 'permission');
    expect(kindOf(await WinHearer().hear()), HearFailureKind.permissionDenied);
  });

  test('FALA-22 Windows sem reconhecedor japonês vira indisponível', () async {
    NativeWin(errorCode: 'unavailable');
    final h = WinHearer();
    expect(kindOf(await h.hear()), HearFailureKind.unavailable);
    expect(h.onlineOnly, false);

    // Outros erros do runner não são falta de japonês.
    NativeWin(errorCode: 'failed');
    expect(kindOf(await WinHearer().hear()), HearFailureKind.failed);
  });

  test('FALA-25 Windows parar interrompe a escuta', () async {
    final native = NativeWin(hold: Completer<Object?>());
    final h = WinHearer();

    final pending = h.hear();
    await pumpEventQueue();
    expect(native.calls, ['hear']);

    await h.stop();

    expect(native.calls, ['hear', 'stop']);
    expect(kindOf(await pending), HearFailureKind.noSpeech);
  });
}
