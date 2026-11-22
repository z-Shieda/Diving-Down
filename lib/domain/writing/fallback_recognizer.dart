import 'dart:isolate';

import 'offline_recognizer.dart';
import 'recognizer.dart';
import 'stroke_library.dart';

/// Online primeiro; sem resposta em [timeout], com erro ou corpo inválido, usa o offline e
/// marca `offline: true` para a tela mostrar o aviso (REC-10, REC-12). Os candidatos passam
/// pelo [CandidateFilter] (REC-13).
class FallbackRecognizer {
  FallbackRecognizer(this.online, this.offline, {this.timeout = const Duration(seconds: 3)});

  final HandwritingRecognizer online;
  final HandwritingRecognizer offline;
  final Duration timeout;

  Future<RecognitionResult> recognize(Ink ink) async {
    try {
      final candidates = await online.recognize(ink).timeout(timeout);
      return RecognitionResult(CandidateFilter.apply(candidates), offline: false);
    } on Object {
      return RecognitionResult(CandidateFilter.apply(await offline.recognize(ink)), offline: true);
    }
  }
}

/// O [OfflineRecognizer] fora da thread da UI, em `Isolate.run`, para não travar o quadro.
class IsolateOfflineRecognizer implements HandwritingRecognizer {
  IsolateOfflineRecognizer(this._recognizer);

  final OfflineRecognizer _recognizer;

  @override
  Future<List<String>> recognize(Ink ink) {
    final recognizer = _recognizer;
    return Isolate.run(() => recognizer.recognize(ink));
  }
}
