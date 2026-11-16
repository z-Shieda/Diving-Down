/// Resultado de um pedido de fala.
enum SpeakResult { spoken, noJapaneseVoice, failed }

/// Fala um texto em japonês, normal ou devagar, e para.
abstract class Speaker {
  /// [owner] é quem pediu a fala (os botões de uma tela), para [stopIfOwner].
  Future<SpeakResult> speak(String text, {required bool slow, Object? owner});

  Future<void> stop();

  /// Para só se a última fala foi pedida por [owner] (VOZ-14): ao sair, uma
  /// linha da lista não corta a fala de outra.
  Future<void> stopIfOwner(Object owner);
}

/// Guarda o dono da última fala. Quem usa implementa [speakText] e [stopSpeaking].
mixin SpeechOwnership implements Speaker {
  Object? _owner;

  /// Dono da última fala; `null` depois de [stop].
  Object? get owner => _owner;

  Future<SpeakResult> speakText(String text, {required bool slow});

  Future<void> stopSpeaking();

  @override
  Future<SpeakResult> speak(String text, {required bool slow, Object? owner}) {
    _owner = owner;
    return speakText(text, slow: slow);
  }

  @override
  Future<void> stop() async {
    _owner = null;
    await stopSpeaking();
  }

  @override
  Future<void> stopIfOwner(Object owner) async {
    if (identical(_owner, owner)) await stop();
  }
}
