import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:diving_down/data/auth_redirect.dart';
import 'package:diving_down/data/google_auth_desktop.dart';
import 'package:diving_down/domain/sync/cloud_auth.dart';
import 'package:diving_down/domain/sync/cloud_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemoryStore implements TokenStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

/// Retorno falso: devolve o código sem servidor e guarda a URL de login.
class _FakeRedirect implements AuthRedirect {
  Uri? opened;
  String? expectedState;
  Object? error;

  @override
  Future<Uri> open() async => Uri.parse('http://127.0.0.1:4567');

  @override
  Future<String> waitFor(Uri authorizeUrl, {required String state}) async {
    opened = authorizeUrl;
    expectedState = state;
    final e = error;
    if (e != null) throw e;
    return 'codigo-do-google';
  }

  @override
  void cancel() {}
}

String _idToken(String email) {
  String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${part({'alg': 'RS256'})}.${part({'email': email, 'sub': '1'})}.assinatura';
}

void main() {
  late _MemoryStore store;
  late _FakeRedirect redirect;
  late List<http.Request> requests;
  late Future<http.Response> Function(http.Request r) handler;

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

  http.Response tokenOk({String access = 'ya29.acesso', String? refresh = '1//refresh'}) => json({
        'access_token': access,
        'token_type': 'Bearer',
        'expires_in': 3599,
        'refresh_token': ?refresh,
        'id_token': _idToken('estudante@gmail.com'),
        'scope': googleScopes.join(' '),
      });

  setUp(() {
    store = _MemoryStore();
    redirect = _FakeRedirect();
    requests = [];
    handler = (r) async => r.url == GoogleAuthDesktop.tokenEndpoint ? tokenOk() : http.Response('', 200);
  });

  GoogleAuthDesktop auth({AuthRedirect? using, DateTime Function()? now}) => GoogleAuthDesktop(
        clientId: 'id-do-pc.apps.googleusercontent.com',
        clientSecret: 'segredo-do-pc',
        client: MockClient((r) {
          requests.add(r);
          return handler(r);
        }),
        redirect: using ?? redirect,
        store: store,
        now: now,
      );

  test('CONN-01 URL de login com escopos, state, PKCE e access_type=offline', () async {
    await auth().signIn();

    final url = redirect.opened!;
    expect('${url.scheme}://${url.host}${url.path}', 'https://accounts.google.com/o/oauth2/v2/auth');
    final q = url.queryParameters;
    expect(q['client_id'], 'id-do-pc.apps.googleusercontent.com');
    expect(q['response_type'], 'code');
    expect(q['redirect_uri'], 'http://127.0.0.1:4567');
    expect(q['scope'], 'https://www.googleapis.com/auth/drive.appdata openid email');
    expect(q['state'], redirect.expectedState);
    expect(q['state'], hasLength(greaterThanOrEqualTo(32)));
    expect(q['code_challenge_method'], 'S256');
    expect(q['code_challenge'], isNotEmpty);
    expect(q['access_type'], 'offline');
    expect(q['prompt'], 'consent');
  });

  test('CONN-01 troca do código manda client_secret e code_verifier', () async {
    final account = await auth().signIn();

    final exchange = requests.single;
    expect(exchange.url, GoogleAuthDesktop.tokenEndpoint);
    final body = exchange.bodyFields;
    expect(body['grant_type'], 'authorization_code');
    expect(body['code'], 'codigo-do-google');
    expect(body['client_id'], 'id-do-pc.apps.googleusercontent.com');
    expect(body['client_secret'], 'segredo-do-pc');
    expect(body['redirect_uri'], 'http://127.0.0.1:4567');
    final challenge = base64Url.encode(sha256.convert(ascii.encode(body['code_verifier']!)).bytes).replaceAll('=', '');
    expect(redirect.opened!.queryParameters['code_challenge'], challenge);
    expect(account.email, 'estudante@gmail.com');
  });

  test('CONN-01 retorno local confere state e PKCE', () async {
    // Servidor local de verdade: o "navegador" volta com o state da URL, ou com outro.
    Uri? opened;
    Future<void> Function(Uri url) browser({required bool sameState}) => (url) async {
          opened = url;
          final back = Uri.parse(url.queryParameters['redirect_uri']!).replace(queryParameters: {
            'code': 'codigo-do-google',
            'state': sameState ? url.queryParameters['state']! : 'state-de-outro',
          });
          final client = HttpClient();
          try {
            await (await client.getUrl(back)).close();
          } finally {
            client.close(force: true);
          }
        };

    final good = LoopbackRedirect(launch: browser(sameState: true));
    final account = await auth(using: good).signIn();
    expect(account.email, 'estudante@gmail.com');
    final body = requests.single.bodyFields;
    expect(Uri.parse(body['redirect_uri']!).host, '127.0.0.1');
    final verifier = body['code_verifier']!;
    expect(verifier.length, greaterThanOrEqualTo(43));
    expect(opened!.queryParameters['code_challenge'],
        base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', ''));
    expect(opened!.queryParameters['code_challenge_method'], 'S256');
    expect(opened.toString(), isNot(contains(verifier)), reason: 'a URL leva só o desafio');

    requests.clear();
    store.values.clear();
    final bad = LoopbackRedirect(launch: browser(sameState: false));
    await expectLater(auth(using: bad).signIn(), throwsA(isA<AuthCancelled>()));
    expect(requests, isEmpty, reason: 'com state errado o código não é trocado');
    expect(store.values, isEmpty);
  });

  test('CONN-03 login cancelado no PC não grava nada', () async {
    redirect.error = const AuthCancelled();

    await expectLater(auth().signIn(), throwsA(isA<AuthCancelled>()));
    expect(store.values, isEmpty);
    expect(requests, isEmpty);
  });

  test('CONN-03 troca do código recusada é falha', () async {
    handler = (_) async => json({'error': 'invalid_client'}, 401);

    await expectLater(auth().signIn(), throwsA(isA<AuthFailed>()));
    expect(store.values, isEmpty);
  });

  test('CONN-05 cofre sem access token', () async {
    await auth().signIn();

    expect(store.values, {
      GoogleAuthDesktop.refreshKey: '1//refresh',
      GoogleAuthDesktop.emailKey: 'estudante@gmail.com',
    });
    expect(store.values.values.join(), isNot(contains('ya29.acesso')));

    // Reabrir o app: continua conectado sem login.
    final reopened = auth();
    expect((await reopened.restore())!.email, 'estudante@gmail.com');
  });

  test('CONN-05 access token na memória e renovado pelo refresh token ao reabrir', () async {
    final first = auth();
    await first.signIn();
    expect(await first.accessToken(), 'ya29.acesso');
    expect(requests, hasLength(1), reason: 'token válido na memória não chama o Google');

    requests.clear();
    handler = (_) async => tokenOk(access: 'ya29.novo', refresh: null);
    final reopened = auth();
    expect(await reopened.accessToken(), 'ya29.novo');
    final body = requests.single.bodyFields;
    expect(body['grant_type'], 'refresh_token');
    expect(body['refresh_token'], '1//refresh');
    expect(body['client_secret'], 'segredo-do-pc');
    expect(store.values[GoogleAuthDesktop.refreshKey], '1//refresh');
  });

  test('CONN-06 refresh recusado com invalid_grant é acesso expirado', () async {
    store.values[GoogleAuthDesktop.refreshKey] = '1//revogado';
    store.values[GoogleAuthDesktop.emailKey] = 'estudante@gmail.com';
    handler = (_) async => json({'error': 'invalid_grant'}, 400);

    await expectLater(auth().accessToken(), throwsA(isA<AuthExpired>()));
  });

  test('CONN-06 sem refresh token é acesso expirado', () async {
    await expectLater(auth().accessToken(), throwsA(isA<AuthExpired>()));
  });

  test('ERR-01 refresh sem rede é sem conexão', () async {
    store.values[GoogleAuthDesktop.refreshKey] = '1//refresh';
    handler = (_) async => throw const SocketException('sem rede');

    await expectLater(
        auth().accessToken(), throwsA(isA<CloudError>().having((e) => e.kind, 'kind', CloudErrorKind.offline)));
  });

  test('CONN-04 desconectar no PC revoga no Google', () async {
    final a = auth();
    await a.signIn();
    requests.clear();

    await a.signOut();

    final revoke = requests.single;
    expect(revoke.method, 'POST');
    expect(revoke.url.toString(), 'https://oauth2.googleapis.com/revoke');
    expect(revoke.bodyFields, {'token': '1//refresh'});
    expect(store.values, isEmpty);
    expect(await auth().restore(), isNull);

    // Sem internet: apaga do aparelho, guarda a revogação e revoga na abertura seguinte.
    await a.signIn();
    requests.clear();
    handler = (_) async => throw const SocketException('sem rede');
    await a.signOut();
    expect(store.values, {GoogleAuthDesktop.pendingRevokeKey: '1//refresh'});

    requests.clear();
    handler = (_) async => http.Response('', 200);
    expect(await auth().restore(), isNull);
    expect(requests.single.url.toString(), 'https://oauth2.googleapis.com/revoke');
    expect(requests.single.bodyFields, {'token': '1//refresh'});
    expect(store.values, isEmpty);
  });
}
