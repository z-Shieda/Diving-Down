import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/google_ids.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CONN-07 sem os IDs do Google nenhuma nuvem disponível', () {
    // O teste roda sem --dart-define: os valores do build vêm vazios.
    expect(GoogleIds.fromEnvironment.desktopClientId, '');
    expect(GoogleIds.fromEnvironment.webClientId, '');
    for (final p in [TargetPlatform.android, TargetPlatform.windows, TargetPlatform.linux]) {
      expect(availableClouds(GoogleIds.fromEnvironment, p), isEmpty, reason: '$p');
    }
  });

  test('CONN-07 com os IDs o Google Drive fica disponível em cada sistema', () {
    const pc = GoogleIds(desktopClientId: 'id-pc', desktopClientSecret: 'segredo');
    const android = GoogleIds(webClientId: 'id-web');

    expect(availableClouds(pc, TargetPlatform.windows), ['google']);
    expect(availableClouds(pc, TargetPlatform.linux), ['google']);
    expect(availableClouds(pc, TargetPlatform.android), isEmpty);
    expect(availableClouds(android, TargetPlatform.android), ['google']);
    expect(availableClouds(android, TargetPlatform.linux), isEmpty);
    expect(availableClouds(const GoogleIds(desktopClientId: 'id-pc'), TargetPlatform.linux), isEmpty);
  });

  test('CONN-07 exemplo versionado com os campos vazios', () {
    final example = jsonDecode(File('google_ids.example.json').readAsStringSync()) as Map<String, dynamic>;

    expect(example, {
      'GOOGLE_DESKTOP_CLIENT_ID': '',
      'GOOGLE_DESKTOP_CLIENT_SECRET': '',
      'GOOGLE_WEB_CLIENT_ID': '',
    });
  });
}
