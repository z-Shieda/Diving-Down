import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('VOZ-15 textos da voz em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor.
    final texts = <(String, String, String)>[
      ('listen', pt.listen, en.listen),
      ('listenSlow', pt.listenSlow, en.listenSlow),
      ('speechNoVoiceTitle', pt.speechNoVoiceTitle, en.speechNoVoiceTitle),
      ('speechStepsAndroid', pt.speechStepsAndroid, en.speechStepsAndroid),
      ('speechStepsWindows', pt.speechStepsWindows, en.speechStepsWindows),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      ('listen', 'Ouvir'),
      ('listenSlow', 'Ouvir devagar'),
      ('speechNoVoiceTitle', 'A voz em japonês não está instalada neste aparelho.'),
      (
        'speechStepsAndroid',
        'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
            '⚙ do mecanismo > Instalar dados de voz > Japonês',
      ),
      (
        'speechStepsWindows',
        'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês',
      ),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      ('listen', 'Listen'),
      ('listenSlow', 'Listen slowly'),
      ('speechNoVoiceTitle', 'The Japanese voice is not installed on this device.'),
      (
        'speechStepsAndroid',
        'Settings > System > Languages & input > Text-to-speech output > '
            'engine ⚙ > Install voice data > Japanese',
      ),
      (
        'speechStepsWindows',
        'Settings > Time & language > Speech > Manage voices > Add voices > Japanese',
      ),
    ]);
  });
}
