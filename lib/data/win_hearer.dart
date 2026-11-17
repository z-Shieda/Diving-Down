import 'package:flutter/services.dart';

import '../domain/speech/hearer.dart';

/// [Hearer] do Windows sobre o canal próprio do runner
/// (`windows/runner/speech_recognition_channel.cpp`), com o reconhecedor
/// japonês do sistema (SAPI, idioma 411), sem internet (AD-011).
class WinHearer implements Hearer {
  WinHearer({MethodChannel? channel}) : _channel = channel ?? const MethodChannel('diving_down/speech_recognition');

  final MethodChannel _channel;

  /// O reconhecedor do Windows é sempre local.
  @override
  bool get onlineOnly => false;

  @override
  Future<HearResult> hear() async {
    try {
      final reply = await _channel.invokeMethod<Map<Object?, Object?>>('hear');
      final heard = [
        for (final a in (reply?['alternatives'] as List<Object?>?) ?? const [])
          if (a is String && a.trim().isNotEmpty) a,
      ];
      return heard.isEmpty ? const HearFailure(HearFailureKind.noSpeech) : Heard(heard);
    } on PlatformException catch (e) {
      return HearFailure(switch (e.code) {
        'no_speech' => HearFailureKind.noSpeech,
        'unavailable' => HearFailureKind.unavailable,
        'permission' => HearFailureKind.permissionDenied,
        _ => HearFailureKind.failed,
      });
    } on MissingPluginException {
      return const HearFailure(HearFailureKind.unavailable);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Sem o canal não há o que parar.
    }
  }
}
