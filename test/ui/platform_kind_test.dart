import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/platform_kind.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('pt'));

  test('LNX-04 Windows e Linux são PC, Android não', () {
    expect(isDesktop(TargetPlatform.android), isFalse);
    expect(isDesktop(TargetPlatform.windows), isTrue);
    expect(isDesktop(TargetPlatform.linux), isTrue);
  });

  test('LNX-14 passos da voz por sistema', () {
    expect(voiceSteps(l, TargetPlatform.android),
        'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
        '⚙ do mecanismo > Instalar dados de voz > Japonês');
    expect(voiceSteps(l, TargetPlatform.windows),
        'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês');
    expect(voiceSteps(l, TargetPlatform.linux),
        'Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic '
        'hts-voice-nitech-jp-atr503-m001');
  });

  test('LNX-20 passos do reconhecedor e do microfone por sistema', () {
    expect(recognizerSteps(l, TargetPlatform.android),
        'Configurações > Sistema > Idiomas e entrada > Reconhecimento de fala no dispositivo > Japonês');
    expect(recognizerSteps(l, TargetPlatform.windows),
        'Configurações > Hora e idioma > Idioma e região > Japonês > Opções de idioma > '
        'Reconhecimento de fala');
    expect(recognizerSteps(l, TargetPlatform.linux), 'O reconhecimento de fala ainda não funciona no Linux.');
    expect(micSteps(l, TargetPlatform.android), 'Configurações > Apps > Diving Down > Permissões > Microfone');
    expect(micSteps(l, TargetPlatform.windows), 'Configurações > Privacidade e segurança > Microfone');
    expect(micSteps(l, TargetPlatform.linux), 'O reconhecimento de fala ainda não funciona no Linux.');
  });
}
