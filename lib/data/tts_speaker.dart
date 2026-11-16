import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../domain/speech/speaker.dart';

/// Valores de `setSpeechRate` do flutter_tts 4.2.5 para a velocidade normal e
/// a metade dela. O plugin converte diferente em cada sistema (design.md, Tech
/// Decisions): Android multiplica por 2 e Windows soma 0.5, então os dois
/// têm o normal em 0.5, mas a metade é 0.25 no Android e 0.0 no Windows.
// SPEC_DEVIATION: design.md (TtsSpeaker) previa `setSpeechRate(normal / 2)`.
// Reason: no Windows o plugin soma 0.5, e 0.25 daria 0.75 da velocidade, não a metade.
class SpeechRates {
  const SpeechRates({required this.normal, required this.slow});

  final double normal;
  final double slow;

  static const android = SpeechRates(normal: 0.5, slow: 0.25);
  static const windows = SpeechRates(normal: 0.5, slow: 0.0);

  static SpeechRates forPlatform(TargetPlatform platform) =>
      platform == TargetPlatform.android ? android : windows;
}

/// A primeira voz japonesa instalada de [voices] (resposta de `getVoices`),
/// como `{name, locale}` para `setVoice`; `null` se não há. O `locale` vale com
/// `-` ou `_` e qualquer caixa (`ja-JP`, `ja_JP`). Voz que exige rede fica de
/// fora (VOZ-10), e também a listada sem os dados: no Android, `features` (unido
/// por tab) com `notInstalled` (VOZ-25).
Map<String, String>? findJapaneseVoice(List<Object?>? voices) {
  for (final v in voices ?? const []) {
    if (v is! Map) continue;
    final name = v['name'];
    final locale = v['locale'];
    if (name is! String || locale is! String) continue;
    if (v['network_required'] == '1') continue;
    final features = v['features'];
    if (features is String && features.split('\t').contains('notInstalled')) continue;
    final tag = locale.toLowerCase().replaceAll('_', '-');
    if (tag == 'ja' || tag.startsWith('ja-')) return {'name': name, 'locale': locale};
  }
  return null;
}

/// [Speaker] com a voz japonesa do sistema, pelo flutter_tts (offline).
///
/// `awaitSpeakCompletion` fica desligado: `speak` responde assim que a fala
/// começa, e o botão volta a responder na hora. Uma fala nova para a anterior
/// com `stop` antes de `speak` (VOZ-13); sem isso o plugin devolve 0 enquanto
/// ainda fala. Erro que o mecanismo informa depois (`speak.onError`, ex.: voz
/// sem dados) chega a quem pediu a fala por [reportFailure] (VOZ-26).
class TtsSpeaker with SpeechOwnership {
  TtsSpeaker({FlutterTts? tts, SpeechRates? rates})
      : _tts = tts ?? FlutterTts(),
        _rates = rates ?? SpeechRates.forPlatform(defaultTargetPlatform) {
    _tts.setErrorHandler((_) => reportFailure());
  }

  final FlutterTts _tts;
  final SpeechRates _rates;

  /// Voz escolhida; procurada de novo enquanto não há, porque o usuário pode
  /// instalar a voz com o app aberto.
  Map<String, String>? _voice;

  @override
  Future<SpeakResult> speakText(String text, {required bool slow}) async {
    if (_voice == null) {
      try {
        _voice = findJapaneseVoice(await _tts.getVoices as List<Object?>?);
      } catch (_) {
        return SpeakResult.noJapaneseVoice;
      }
      if (_voice == null) return SpeakResult.noJapaneseVoice;
    }
    try {
      await _tts.stop();
      await _tts.setVoice(_voice!);
      await _tts.setSpeechRate(slow ? _rates.slow : _rates.normal);
      return await _tts.speak(text) == 1 ? SpeakResult.spoken : SpeakResult.failed;
    } catch (_) {
      return SpeakResult.failed;
    }
  }

  @override
  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Sem mecanismo de voz não há o que parar.
    }
  }
}
