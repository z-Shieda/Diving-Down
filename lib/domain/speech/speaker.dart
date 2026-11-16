/// Resultado de um pedido de fala.
enum SpeakResult { spoken, noJapaneseVoice, failed }

/// Fala um texto em japonês, normal ou devagar, e para.
abstract class Speaker {
  /// [owner] é quem pediu a fala (os botões de uma tela), para [stopIfOwner].
  /// [onFailure] é chamado se o mecanismo informar erro depois que a fala
  /// começou (VOZ-26); uma fala parada ou trocada por outra não o chama mais.
  Future<SpeakResult> speak(
    String text, {
    required bool slow,
    Object? owner,
    void Function()? onFailure,
  });

  Future<void> stop();

  /// Para só se a última fala foi pedida por [owner] (VOZ-14): ao sair, uma
  /// linha da lista não corta a fala de outra.
  Future<void> stopIfOwner(Object owner);
}

/// Guarda o dono da última fala. Quem usa implementa [speakText] e [stopSpeaking].
mixin SpeechOwnership implements Speaker {
  Object? _owner;
  void Function()? _onFailure;

  /// Dono da última fala; `null` depois de [stop].
  Object? get owner => _owner;

  Future<SpeakResult> speakText(String text, {required bool slow});

  Future<void> stopSpeaking();

  /// Erro do mecanismo na fala em curso: avisa quem a pediu, uma vez só.
  void reportFailure() {
    final onFailure = _onFailure;
    _onFailure = null;
    onFailure?.call();
  }

  @override
  Future<SpeakResult> speak(
    String text, {
    required bool slow,
    Object? owner,
    void Function()? onFailure,
  }) async {
    _owner = owner;
    _onFailure = onFailure;
    final result = await speakText(text, slow: slow);
    // Sem fala começada, quem pediu já sabe pelo resultado.
    if (result != SpeakResult.spoken && identical(_onFailure, onFailure)) _onFailure = null;
    return result;
  }

  @override
  Future<void> stop() async {
    _owner = null;
    _onFailure = null;
    await stopSpeaking();
  }

  @override
  Future<void> stopIfOwner(Object owner) async {
    if (identical(_owner, owner)) await stop();
  }
}
