import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/auth_redirect.dart';
import 'package:diving_down/domain/sync/cloud_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faz o pedido de retorno de verdade, como o navegador.
Future<(int, String)> _get(Uri url) async {
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(url)).close();
    return (response.statusCode, await response.transform(utf8.decoder).join());
  } finally {
    client.close(force: true);
  }
}

void main() {
  test('CONN-01 retorno local devolve o code e mostra Pode voltar ao app', () async {
    late Uri redirect;
    (int, String)? page;
    final r = LoopbackRedirect(launch: (url) async {
      expect(url.toString(), 'https://accounts.google.com/o/oauth2/v2/auth?x=1');
      page = await _get(redirect.replace(queryParameters: {'code': 'codigo-1', 'state': 'abc'}));
    });
    redirect = await r.open();

    expect(redirect.host, '127.0.0.1');
    expect(redirect.port, greaterThan(0));
    expect(r.address, InternetAddress.loopbackIPv4);

    final code = await r.waitFor(Uri.parse('https://accounts.google.com/o/oauth2/v2/auth?x=1'), state: 'abc');

    expect(code, 'codigo-1');
    expect(page!.$1, 200);
    expect(page!.$2, contains('Pode voltar ao app.'));
    expect(r.address, isNull, reason: 'o servidor fecha depois do retorno');
  });

  test('CONN-03 retorno com state errado é cancelado', () async {
    late Uri redirect;
    final r = LoopbackRedirect(
        launch: (_) async => _get(redirect.replace(queryParameters: {'code': 'codigo-1', 'state': 'outro'})));
    redirect = await r.open();

    await expectLater(r.waitFor(Uri.parse('https://accounts.google.com/'), state: 'abc'), throwsA(isA<AuthCancelled>()));
  });

  test('CONN-03 retorno com error=access_denied é cancelado', () async {
    late Uri redirect;
    final r = LoopbackRedirect(
        launch: (_) async => _get(redirect.replace(queryParameters: {'error': 'access_denied', 'state': 'abc'})));
    redirect = await r.open();

    await expectLater(r.waitFor(Uri.parse('https://accounts.google.com/'), state: 'abc'), throwsA(isA<AuthCancelled>()));
  });

  test('CONN-03 sem retorno até o fim da espera é cancelado', () async {
    final r = LoopbackRedirect(launch: (_) async {}, timeout: const Duration(milliseconds: 50));
    await r.open();

    await expectLater(r.waitFor(Uri.parse('https://accounts.google.com/'), state: 'abc'), throwsA(isA<AuthCancelled>()));
  });

  test('CONN-03 Cancelar na tela interrompe a espera', () async {
    late LoopbackRedirect r;
    r = LoopbackRedirect(launch: (_) async => r.cancel());
    await r.open();

    await expectLater(r.waitFor(Uri.parse('https://accounts.google.com/'), state: 'abc'), throwsA(isA<AuthCancelled>()));
    expect(r.address, isNull);
  });

  test('CONN-01 espera de 5 minutos por padrão', () {
    expect(LoopbackRedirect(launch: (_) async {}).timeout, const Duration(minutes: 5));
  });
}
