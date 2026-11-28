import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:oauth2/oauth2.dart' as oauth2;

import '../domain/sync/cloud_auth.dart';
import '../domain/sync/cloud_file.dart';
import 'auth_redirect.dart';

/// Cofre do sistema: guarda só refresh token, e-mail e revogação pendente (segurança, item 6).
abstract class TokenStore {
  Future<String?> read(String key);

  /// `null` apaga.
  Future<void> write(String key, String? value);
}

/// `flutter_secure_storage`: no Windows, arquivo cifrado; no Linux, `libsecret`.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String? value) => _storage.write(key: key, value: value);
}

/// Escopos do Google (segurança, item 2): só a pasta do app e o e-mail.
const googleScopes = ['https://www.googleapis.com/auth/drive.appdata', 'openid', 'email'];

/// Login do Google no Windows e no Linux: `oauth2` com PKCE e retorno local (design "Login e token").
class GoogleAuthDesktop implements CloudAuth {
  GoogleAuthDesktop({
    required this.clientId,
    required this.clientSecret,
    required this._client,
    required this._redirect,
    this._store = const SecureTokenStore(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static final authorizationEndpoint = Uri.parse('https://accounts.google.com/o/oauth2/v2/auth');
  static final tokenEndpoint = Uri.parse('https://oauth2.googleapis.com/token');
  static final revokeEndpoint = Uri.parse('https://oauth2.googleapis.com/revoke');

  static const refreshKey = 'google.refreshToken';
  static const emailKey = 'google.email';
  static const pendingRevokeKey = 'google.pendingRevoke';

  final String clientId;
  final String clientSecret;
  final http.Client _client;
  final AuthRedirect _redirect;
  final TokenStore _store;
  final DateTime Function() _now;

  /// Só na memória (segurança, item 6).
  String? _accessToken;
  DateTime? _expiration;

  @override
  String get cloud => 'google';

  /// "Cancelar" na tela durante o login.
  void cancel() => _redirect.cancel();

  @override
  Future<CloudAccount?> restore() async {
    // Desconexão feita sem internet: revoga agora (CONN-04).
    final pending = await _store.read(pendingRevokeKey);
    if (pending != null && await _revoke(pending)) await _store.write(pendingRevokeKey, null);
    final refresh = await _store.read(refreshKey);
    final email = await _store.read(emailKey);
    return refresh == null || email == null ? null : CloudAccount(email);
  }

  @override
  Future<CloudAccount> signIn() async {
    final grant = oauth2.AuthorizationCodeGrant(clientId, authorizationEndpoint, tokenEndpoint,
        secret: clientSecret, basicAuth: false, httpClient: _client);
    final state = _random();
    final redirectUri = await _redirect.open();
    final base = grant.getAuthorizationUrl(redirectUri, scopes: googleScopes, state: state);
    // access_type=offline e prompt=consent: o Google manda o refresh token.
    final url = base.replace(queryParameters: {...base.queryParameters, 'access_type': 'offline', 'prompt': 'consent'});
    final code = await _redirect.waitFor(url, state: state);
    final oauth2.Credentials credentials;
    try {
      credentials = (await grant.handleAuthorizationCode(code)).credentials;
    } on Exception {
      throw const AuthFailed();
    }
    final email = _email(credentials.idToken);
    final refresh = credentials.refreshToken;
    if (email == null || refresh == null) throw const AuthFailed();
    await _store.write(refreshKey, refresh);
    await _store.write(emailKey, email);
    _accessToken = credentials.accessToken;
    _expiration = credentials.expiration;
    return CloudAccount(email);
  }

  @override
  Future<String> accessToken({bool refresh = false}) async {
    final cached = _accessToken;
    final expiration = _expiration;
    if (!refresh && cached != null && (expiration == null || _now().isBefore(expiration.subtract(_margin)))) {
      return cached;
    }
    final refreshToken = await _store.read(refreshKey);
    if (refreshToken == null) throw const AuthExpired();
    final oauth2.Credentials renewed;
    try {
      renewed = await oauth2.Credentials('', refreshToken: refreshToken, tokenEndpoint: tokenEndpoint)
          .refresh(identifier: clientId, secret: clientSecret, basicAuth: false, httpClient: _client);
    } on oauth2.AuthorizationException catch (e) {
      // Refresh recusado: expirado ou revogado (CONN-06).
      if (e.error == 'invalid_grant') throw const AuthExpired();
      throw const CloudError(CloudErrorKind.offline);
    } on Exception {
      throw const CloudError(CloudErrorKind.offline);
    }
    if (renewed.refreshToken != null && renewed.refreshToken != refreshToken) {
      await _store.write(refreshKey, renewed.refreshToken);
    }
    _accessToken = renewed.accessToken;
    _expiration = renewed.expiration;
    return renewed.accessToken;
  }

  /// Revoga no Google e só então apaga; sem internet, apaga e guarda a revogação para a próxima
  /// abertura (CONN-04, segurança item 5).
  @override
  Future<void> signOut() async {
    final refreshToken = await _store.read(refreshKey);
    _accessToken = null;
    _expiration = null;
    if (refreshToken != null && !await _revoke(refreshToken)) {
      await _store.write(pendingRevokeKey, refreshToken);
    }
    await _store.write(refreshKey, null);
    await _store.write(emailKey, null);
  }

  static const _margin = Duration(minutes: 1);

  /// true se o Google respondeu (200, ou 400 de token que já não vale).
  Future<bool> _revoke(String token) async {
    try {
      final response = await _client
          .post(revokeEndpoint, body: {'token': token}).timeout(const Duration(seconds: 15));
      return response.statusCode == 200 || response.statusCode == 400;
    } on Exception {
      return false;
    }
  }

  static String _random() {
    final r = Random.secure();
    return base64Url.encode(List.generate(32, (_) => r.nextInt(256))).replaceAll('=', '');
  }

  /// Campo `email` do `id_token` (JWT; veio direto do Google pela troca em HTTPS).
  static String? _email(String? idToken) {
    final parts = idToken?.split('.');
    if (parts == null || parts.length < 2) return null;
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      return (payload as Map<String, dynamic>)['email'] as String?;
    } on Object {
      return null;
    }
  }
}
