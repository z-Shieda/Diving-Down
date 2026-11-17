import 'dart:async';

import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../domain/speech/hearer.dart';

/// Códigos de erro do Android que viram cada falha (design.md, Tech Decisions;
/// `SpeechToTextPlugin.kt:761-776`).
const _noSpeechErrors = {'error_no_match', 'error_speech_timeout'};
const _languageErrors = {'error_language_not_supported', 'error_language_unavailable'};
const _networkErrors = {'error_network', 'error_network_timeout', 'error_server_disconnected'};

/// [Hearer] do Android sobre o `speech_to_text` 7.5.0: ja-JP offline primeiro
/// e, sem o modelo offline, o reconhecimento online do sistema (FALA-23).
class SttHearer implements Hearer {
  SttHearer({SpeechToText? stt, this.doneGrace = const Duration(milliseconds: 500)})
      : _stt = stt ?? SpeechToText();

  final SpeechToText _stt;

  /// Espera depois de um "terminou sem resultado": o plugin manda o erro
  /// por `handler.post`, então ele pode chegar depois do status
  /// (`SpeechToTextPlugin.kt:778-781`, `:790-797`).
  final Duration doneGrace;

  /// Id do japonês em `locales()` (ex.: `ja_JP`); procurado uma vez.
  String? _localeId;

  Completer<HearResult>? _pending;
  Timer? _graceTimer;

  @override
  bool onlineOnly = false;

  @override
  Future<HearResult> hear() async {
    final bool ready;
    try {
      ready = await _stt.initialize();
    } on PlatformException catch (e) {
      return HearFailure(e.code == 'recognizerNotAvailable' ? HearFailureKind.unavailable : HearFailureKind.failed);
    }
    if (!ready) return const HearFailure(HearFailureKind.permissionDenied);

    if (_localeId == null) {
      final List<LocaleName> locales;
      try {
        locales = await _stt.locales();
      } catch (_) {
        return const HearFailure(HearFailureKind.failed);
      }
      // Lista vazia é "o aparelho não disse" (o plugin devolve vazio quando
      // não consegue ler os detalhes); só uma lista sem japonês é a FALA-22.
      final ja = [for (final l in locales) if (_isJapanese(l.localeId)) l.localeId];
      if (locales.isNotEmpty && ja.isEmpty) return const HearFailure(HearFailureKind.unavailable);
      _localeId = ja.isEmpty ? 'ja_JP' : ja.first;
    }

    final offline = await _listen(onDevice: !onlineOnly);
    if (offline is! _LanguageMissing) return offline as HearResult;
    if (onlineOnly) return const HearFailure(HearFailureKind.unavailable);
    final online = await _listen(onDevice: false);
    if (online is _LanguageMissing) return const HearFailure(HearFailureKind.unavailable);
    if (online is Heard) onlineOnly = true;
    return online as HearResult;
  }

  static bool _isJapanese(String id) {
    final tag = id.toLowerCase().replaceAll('_', '-');
    return tag == 'ja' || tag.startsWith('ja-');
  }

  /// Uma escuta; devolve um [HearResult] ou [_LanguageMissing].
  Future<Object> _listen({required bool onDevice}) async {
    final done = Completer<Object>();
    void finish(Object result) {
      _graceTimer?.cancel();
      if (!done.isCompleted) done.complete(result);
    }

    _graceTimer?.cancel();
    _pending = Completer<HearResult>();
    _pending!.future.then(finish);
    _stt.errorListener = (SpeechRecognitionError e) {
      final msg = e.errorMsg;
      if (_noSpeechErrors.contains(msg)) return finish(const HearFailure(HearFailureKind.noSpeech));
      if (_languageErrors.contains(msg)) return finish(const _LanguageMissing());
      if (_networkErrors.contains(msg)) return finish(const HearFailure(HearFailureKind.noInternet));
      if (msg == 'error_permission') return finish(const HearFailure(HearFailureKind.permissionDenied));
      finish(const HearFailure(HearFailureKind.failed));
    };
    _stt.statusListener = (status) {
      if (status != SpeechToText.doneStatus || done.isCompleted) return;
      _graceTimer?.cancel();
      _graceTimer = Timer(doneGrace, () => finish(const HearFailure(HearFailureKind.noSpeech)));
    };
    try {
      await _stt.listen(
        onResult: (SpeechRecognitionResult r) {
          if (!r.finalResult) return;
          final heard = [for (final a in r.alternates) if (a.recognizedWords.trim().isNotEmpty) a.recognizedWords];
          finish(heard.isEmpty ? const HearFailure(HearFailureKind.noSpeech) : Heard(heard));
        },
        listenOptions: SpeechListenOptions(
          localeId: _localeId,
          onDevice: onDevice,
          partialResults: false,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
      );
    } catch (_) {
      finish(const HearFailure(HearFailureKind.failed));
    }
    final result = await done.future;
    _pending = null;
    return result;
  }

  @override
  Future<void> stop() async {
    _pending?.complete(const HearFailure(HearFailureKind.noSpeech));
    _pending = null;
    try {
      await _stt.stop();
    } catch (_) {
      // Sem reconhecedor não há o que parar.
    }
  }
}

/// O idioma não existe neste modo (offline ou online).
class _LanguageMissing {
  const _LanguageMissing();
}
