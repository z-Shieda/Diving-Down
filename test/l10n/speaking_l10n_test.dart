import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FALA-26 textos da fala em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor.
    final texts = <(String, String, String)>[
      ('speak', pt.speak, en.speak),
      ('speakNoEligible', pt.speakNoEligible, en.speakNoEligible),
      ('speakWordCounter', pt.speakWordCounter(1, 10), en.speakWordCounter(1, 10)),
      ('speakMicrophone', pt.speakMicrophone, en.speakMicrophone),
      ('speakListening', pt.speakListening, en.speakListening),
      ('speakHeard', pt.speakHeard, en.speakHeard),
      ('speakBest', pt.speakBest(90), en.speakBest(90)),
      ('speakNoSpeech', pt.speakNoSpeech, en.speakNoSpeech),
      ('speakMicTitle', pt.speakMicTitle, en.speakMicTitle),
      ('speakMicStepsAndroid', pt.speakMicStepsAndroid, en.speakMicStepsAndroid),
      ('speakMicStepsWindows', pt.speakMicStepsWindows, en.speakMicStepsWindows),
      ('speakUnavailableTitle', pt.speakUnavailableTitle, en.speakUnavailableTitle),
      ('speakRecognizerStepsAndroid', pt.speakRecognizerStepsAndroid, en.speakRecognizerStepsAndroid),
      ('speakRecognizerStepsWindows', pt.speakRecognizerStepsWindows, en.speakRecognizerStepsWindows),
      ('speakOnline', pt.speakOnline, en.speakOnline),
      ('speakNoInternet', pt.speakNoInternet, en.speakNoInternet),
      ('speakNext', pt.speakNext, en.speakNext),
      ('speakResult', pt.speakResult, en.speakResult),
      ('speakAverage', pt.speakAverage, en.speakAverage),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      ('speak', 'Falar'),
      ('speakNoEligible', 'Revise alguns cartões com japonês deste deck antes de praticar a fala.'),
      ('speakWordCounter', 'Palavra 1 de 10'),
      ('speakMicrophone', 'Microfone'),
      ('speakListening', 'Ouvindo…'),
      ('speakHeard', 'Ouvido:'),
      ('speakBest', 'Melhor: 90%'),
      ('speakNoSpeech', 'Não ouvi nada. Tente de novo.'),
      ('speakMicTitle', 'O app precisa do microfone para ouvir você.'),
      ('speakMicStepsAndroid', 'Configurações > Apps > Diving Down > Permissões > Microfone'),
      ('speakMicStepsWindows', 'Configurações > Privacidade e segurança > Microfone'),
      ('speakUnavailableTitle', 'O reconhecimento de fala em japonês não está disponível neste aparelho.'),
      (
        'speakRecognizerStepsAndroid',
        'Configurações > Sistema > Idiomas e entrada > Reconhecimento de fala no dispositivo > Japonês',
      ),
      (
        'speakRecognizerStepsWindows',
        'Configurações > Hora e idioma > Idioma e região > Japonês > Opções de idioma > '
            'Reconhecimento de fala',
      ),
      ('speakOnline', 'Usando o reconhecimento online: precisa de internet.'),
      ('speakNoInternet', 'Sem internet. O reconhecimento de japonês deste aparelho precisa de conexão.'),
      ('speakNext', 'Próxima'),
      ('speakResult', 'Resultado'),
      ('speakAverage', 'Média'),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      ('speak', 'Speak'),
      ('speakNoEligible', 'Review some cards with Japanese in this deck before practicing speaking.'),
      ('speakWordCounter', 'Word 1 of 10'),
      ('speakMicrophone', 'Microphone'),
      ('speakListening', 'Listening…'),
      ('speakHeard', 'Heard:'),
      ('speakBest', 'Best: 90%'),
      ('speakNoSpeech', "I didn't hear anything. Try again."),
      ('speakMicTitle', 'The app needs the microphone to hear you.'),
      ('speakMicStepsAndroid', 'Settings > Apps > Diving Down > Permissions > Microphone'),
      ('speakMicStepsWindows', 'Settings > Privacy & security > Microphone'),
      ('speakUnavailableTitle', 'Japanese speech recognition is not available on this device.'),
      (
        'speakRecognizerStepsAndroid',
        'Settings > System > Languages & input > On-device speech recognition > Japanese',
      ),
      (
        'speakRecognizerStepsWindows',
        'Settings > Time & language > Language & region > Japanese > Language options > '
            'Speech recognition',
      ),
      ('speakOnline', 'Using online recognition: needs internet.'),
      ('speakNoInternet', 'No internet. This device needs a connection to recognize Japanese.'),
      ('speakNext', 'Next'),
      ('speakResult', 'Result'),
      ('speakAverage', 'Average'),
    ]);
    for (final t in texts) {
      expect(t.$2, isNot(t.$3), reason: t.$1);
    }
  });
}
