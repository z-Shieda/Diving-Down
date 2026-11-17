import 'dart:async';

import 'package:diving_down/domain/speech/hearer.dart';

/// Hearer dos testes: devolve resultados roteirizados, sem microfone.
class FakeHearer implements Hearer {
  FakeHearer([List<HearResult>? results]) : results = results ?? [];

  /// Resultados de cada `hear`, na ordem; acabando, repete o último.
  final List<HearResult> results;

  /// Quando posto, o próximo `hear` espera por ele (para ver "Ouvindo…").
  Completer<HearResult>? pending;

  /// Quantas vezes `hear` foi chamado.
  int hears = 0;

  /// Quantas vezes `stop` foi chamado.
  int stops = 0;

  @override
  bool onlineOnly = false;

  @override
  Future<HearResult> hear() {
    hears++;
    final waiting = pending;
    if (waiting != null) {
      pending = null;
      return waiting.future;
    }
    if (results.isEmpty) return Future.value(const HearFailure(HearFailureKind.noSpeech));
    return Future.value(results.length > 1 ? results.removeAt(0) : results.first);
  }

  @override
  Future<void> stop() async => stops++;
}
