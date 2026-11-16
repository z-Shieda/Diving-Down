import 'package:diving_down/domain/speech/speaker.dart';

/// Um pedido de fala gravado pelo [FakeSpeaker].
typedef SpeakCall = ({String text, bool slow, Object? owner});

/// Speaker dos testes: grava cada fala e cada parada, sem som.
class FakeSpeaker with SpeechOwnership {
  /// Resultado devolvido a cada fala.
  SpeakResult result = SpeakResult.spoken;

  final List<SpeakCall> calls = [];

  /// Paradas pedidas por [stop] ou por um [stopIfOwner] do dono.
  int stops = 0;

  @override
  Future<SpeakResult> speak(
    String text, {
    required bool slow,
    Object? owner,
    void Function()? onFailure,
  }) {
    calls.add((text: text, slow: slow, owner: owner));
    return super.speak(text, slow: slow, owner: owner, onFailure: onFailure);
  }

  @override
  Future<SpeakResult> speakText(String text, {required bool slow}) async => result;

  @override
  Future<void> stopSpeaking() async => stops++;
}
