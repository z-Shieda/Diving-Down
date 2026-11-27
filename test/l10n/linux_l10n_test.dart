import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LNX-14 LNX-20 textos do Linux em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor.
    final texts = <(String, String, String)>[
      ('speechStepsLinux', pt.speechStepsLinux, en.speechStepsLinux),
      ('speakRecognizerStepsLinux', pt.speakRecognizerStepsLinux, en.speakRecognizerStepsLinux),
      ('speakMicStepsLinux', pt.speakMicStepsLinux, en.speakMicStepsLinux),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      (
        'speechStepsLinux',
        'Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic '
            'hts-voice-nitech-jp-atr503-m001',
      ),
      ('speakRecognizerStepsLinux', 'O reconhecimento de fala ainda não funciona no Linux.'),
      ('speakMicStepsLinux', 'O reconhecimento de fala ainda não funciona no Linux.'),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      (
        'speechStepsLinux',
        'Install the voice in a terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic '
            'hts-voice-nitech-jp-atr503-m001',
      ),
      ('speakRecognizerStepsLinux', 'Speech recognition does not work on Linux yet.'),
      ('speakMicStepsLinux', 'Speech recognition does not work on Linux yet.'),
    ]);
  });
}
