import 'package:google_sign_in/google_sign_in.dart';

import '../domain/sync/cloud_auth.dart';
import '../domain/sync/cloud_file.dart';

/// O que o app usa do `google_sign_in` 7 (interface fina, trocada por um falso nos testes).
/// Erros chegam como [GoogleSignInException].
abstract class GoogleSignInPort {
  Future<void> initialize({required String serverClientId});

  /// Folha de contas do Android; devolve o e-mail.
  Future<String> authenticate();

  /// Sessão guardada pelo Android, sem interface; e-mail ou nulo.
  Future<String?> attemptLightweightAuthentication();

  /// Pede os escopos, com interface se preciso (vem de um toque); devolve o access token.
  Future<String> authorizeScopes(List<String> scopes);

  /// Access token sem interface; nulo se a autorização não vale mais.
  Future<String?> authorizationForScopes(List<String> scopes);

  /// Esquece um access token recusado, para o próximo ser novo.
  Future<void> clearAuthorizationToken(String accessToken);

  /// Sai e revoga o acesso deste app no Google.
  Future<void> disconnect();
}

/// [GoogleSignInPort] com o plugin de verdade.
class PluginGoogleSignIn implements GoogleSignInPort {
  GoogleSignIn get _plugin => GoogleSignIn.instance;
  GoogleSignInAccount? _account;

  GoogleSignInAuthorizationClient get _client => _account?.authorizationClient ?? _plugin.authorizationClient;

  @override
  Future<void> initialize({required String serverClientId}) => _plugin.initialize(serverClientId: serverClientId);

  @override
  Future<String> authenticate() async => (_account = await _plugin.authenticate()).email;

  @override
  Future<String?> attemptLightweightAuthentication() async {
    _account = await _plugin.attemptLightweightAuthentication();
    return _account?.email;
  }

  @override
  Future<String> authorizeScopes(List<String> scopes) async => (await _client.authorizeScopes(scopes)).accessToken;

  @override
  Future<String?> authorizationForScopes(List<String> scopes) async =>
      (await _client.authorizationForScopes(scopes))?.accessToken;

  @override
  Future<void> clearAuthorizationToken(String accessToken) =>
      _client.clearAuthorizationToken(accessToken: accessToken);

  @override
  Future<void> disconnect() async {
    _account = null;
    await _plugin.disconnect();
  }
}

/// Login do Google no Android (design "Login e token", Android).
class GoogleAuthAndroid implements CloudAuth {
  GoogleAuthAndroid({required this.serverClientId, GoogleSignInPort? plugin})
      : _plugin = plugin ?? PluginGoogleSignIn();

  static const driveScopes = ['https://www.googleapis.com/auth/drive.appdata'];

  /// ID do cliente Web (o `google_sign_in` pede como `serverClientId`).
  final String serverClientId;
  final GoogleSignInPort _plugin;
  Future<void>? _initialized;
  String? _token;

  @override
  String get cloud => 'google';

  Future<void> _init() => _initialized ??= _plugin.initialize(serverClientId: serverClientId);

  @override
  Future<CloudAccount?> restore() async {
    try {
      await _init();
      final email = await _plugin.attemptLightweightAuthentication();
      return email == null ? null : CloudAccount(email);
    } on GoogleSignInException {
      return null;
    }
  }

  @override
  Future<CloudAccount> signIn() async {
    try {
      await _init();
      final email = await _plugin.authenticate();
      _token = await _plugin.authorizeScopes(driveScopes);
      return CloudAccount(email);
    } on GoogleSignInException catch (e) {
      throw switch (e.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted ||
        GoogleSignInExceptionCode.uiUnavailable =>
          const AuthCancelled(),
        _ => const AuthFailed(),
      };
    } on Exception {
      throw const AuthFailed();
    }
  }

  @override
  Future<String> accessToken({bool refresh = false}) async {
    final old = _token;
    try {
      await _init();
      if (refresh && old != null) await _plugin.clearAuthorizationToken(old);
      final token = _token = await _plugin.authorizationForScopes(driveScopes);
      // Sem autorização silenciosa: o acesso foi recusado (CONN-06).
      if (token == null) throw const AuthExpired();
      return token;
    } on GoogleSignInException {
      throw const CloudError(CloudErrorKind.offline);
    }
  }

  @override
  Future<void> signOut() async {
    _token = null;
    try {
      await _init();
      await _plugin.disconnect();
    } on GoogleSignInException {
      // Desconectar não espera o Google: os dados ficam e a sincronização para.
    }
  }
}
