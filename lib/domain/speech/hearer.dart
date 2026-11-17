/// Por que uma escuta não trouxe texto (FALA-20 a 24).
enum HearFailureKind { noSpeech, permissionDenied, unavailable, noInternet, failed }

/// Resultado de uma escuta.
sealed class HearResult {
  const HearResult();
}

/// O que o reconhecedor ouviu: todas as hipóteses, a mais provável primeiro.
class Heard extends HearResult {
  const Heard(this.alternatives);

  final List<String> alternatives;
}

/// A escuta falhou; [kind] diz o motivo.
class HearFailure extends HearResult {
  const HearFailure(this.kind);

  final HearFailureKind kind;
}

/// Ouve uma fala em japonês (ja-JP) e para.
abstract class Hearer {
  /// Ouve uma frase e devolve as alternativas ou a falha (FALA-07).
  Future<HearResult> hear();

  /// Para a escuta em curso (FALA-25).
  Future<void> stop();

  /// Verdade depois que o offline faltou e o online funcionou (FALA-23).
  bool get onlineOnly;
}
