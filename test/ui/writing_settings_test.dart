import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('HIDE-04 esconder é lembrado', () async {
    SharedPreferences.setMockInitialValues({});

    // Primeira abertura: as traduções aparecem.
    final first = WritingSettings(await SharedPreferences.getInstance());
    expect(first.hideTranslations, isFalse);
    var notified = 0;
    first.addListener(() => notified++);

    await first.setHideTranslations(true);
    expect(first.hideTranslations, isTrue);
    expect(notified, 1);

    // Reabrir o app: lê da preferência guardada.
    expect(WritingSettings(await SharedPreferences.getInstance()).hideTranslations, isTrue);
    expect((await SharedPreferences.getInstance()).getBool('writing_hide_translations'), isTrue);

    await first.setHideTranslations(false);
    expect(WritingSettings(await SharedPreferences.getInstance()).hideTranslations, isFalse);

    // Um app com a escolha já gravada abre escondido.
    SharedPreferences.setMockInitialValues({'writing_hide_translations': true});
    expect(WritingSettings(await SharedPreferences.getInstance()).hideTranslations, isTrue);
  });
}
