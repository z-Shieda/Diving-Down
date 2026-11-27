import 'package:diving_down/ui/app.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_shell_test.dart' show on;

void main() {
  test('LNX-05 kanji serifado no Linux', () async {
    await on(TargetPlatform.linux, () async {
      final style = kanjiSerif();
      expect(style.fontFamily, 'Noto Serif CJK JP');
      expect(style.fontFamilyFallback, ['serif']);
    });
    // Windows e Android sem mudança.
    await on(TargetPlatform.windows, () async {
      expect(kanjiSerif().fontFamily, 'Yu Mincho');
      expect(kanjiSerif().fontFamilyFallback, ['MS Mincho', 'serif']);
    });
    await on(TargetPlatform.android, () async => expect(kanjiSerif().fontFamily, 'serif'));
  });
}
