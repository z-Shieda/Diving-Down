import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:diving_down/l10n/initial_locale.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> readArb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, Object?>;

Set<String> messageKeys(Map<String, Object?> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  test('UI-01 pt e en têm as mesmas chaves', () {
    final pt = readArb('app_pt.arb');
    final en = readArb('app_en.arb');

    expect(messageKeys(pt), isNotEmpty);
    expect(messageKeys(en), messageKeys(pt));
    for (final key in messageKeys(pt)) {
      expect((en[key] as String).trim(), isNotEmpty, reason: key);
      expect((pt[key] as String).trim(), isNotEmpty, reason: key);
    }
  });

  test('UI-02 idioma inicial segue o sistema', () {
    expect(initialLocale(const Locale('pt', 'BR')), const Locale('pt'));
    expect(initialLocale(const Locale('en', 'US')), const Locale('en'));
    expect(initialLocale(const Locale('ja', 'JP')), const Locale('pt'));
  });
}
