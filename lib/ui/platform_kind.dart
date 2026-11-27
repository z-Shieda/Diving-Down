import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';

/// AD-012: Windows e Linux são PC (janela larga, barra lateral).
bool isDesktop(TargetPlatform p) => p == TargetPlatform.windows || p == TargetPlatform.linux;

/// Passos para instalar a voz japonesa no sistema [p] (VOZ-11, LNX-14).
String voiceSteps(AppLocalizations l, TargetPlatform p) => switch (p) {
      TargetPlatform.windows => l.speechStepsWindows,
      TargetPlatform.linux => l.speechStepsLinux,
      _ => l.speechStepsAndroid,
    };

/// Passos para ter o reconhecedor de japonês no sistema [p] (FALA-22, LNX-20).
String recognizerSteps(AppLocalizations l, TargetPlatform p) => switch (p) {
      TargetPlatform.windows => l.speakRecognizerStepsWindows,
      TargetPlatform.linux => l.speakRecognizerStepsLinux,
      _ => l.speakRecognizerStepsAndroid,
    };

/// Passos para liberar o microfone no sistema [p] (FALA-21).
String micSteps(AppLocalizations l, TargetPlatform p) => switch (p) {
      TargetPlatform.windows => l.speakMicStepsWindows,
      TargetPlatform.linux => l.speakMicStepsLinux,
      _ => l.speakMicStepsAndroid,
    };
