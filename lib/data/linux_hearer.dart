import '../domain/speech/hearer.dart';

/// [Hearer] do Linux: o reconhecimento de fala ainda não existe lá, então toda
/// escuta responde "indisponível" e a tela mostra o aviso (LNX-20).
class LinuxHearer implements Hearer {
  const LinuxHearer();

  @override
  bool get onlineOnly => false;

  @override
  Future<HearResult> hear() async => const HearFailure(HearFailureKind.unavailable);

  @override
  Future<void> stop() async {}
}
