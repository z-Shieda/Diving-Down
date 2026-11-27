/// A conta conectada.
class CloudAccount {
  const CloudAccount(this.email);

  final String email;
}

/// O usuário cancelou o login, ou ele demorou demais (CONN-03).
class AuthCancelled implements Exception {
  const AuthCancelled();
}

/// O login falhou (configuração, rede) (CONN-03).
class AuthFailed implements Exception {
  const AuthFailed();
}

/// O acesso guardado foi recusado: expirado ou revogado (CONN-06).
class AuthExpired implements Exception {
  const AuthExpired();
}

/// Login numa nuvem: entrar, token válido, sair.
abstract class CloudAuth {
  /// Identificador gravado em `SyncState.cloud` (`google`).
  String get cloud;

  /// A conta guardada neste aparelho, sem pedir login (CONN-05); nula se não há.
  Future<CloudAccount?> restore();

  /// Abre o login (CONN-01); lança [AuthCancelled] ou [AuthFailed].
  Future<CloudAccount> signIn();

  /// Token de acesso válido, renovado se preciso; lança [AuthExpired].
  Future<String> accessToken();

  /// Sai e esquece o acesso (CONN-04).
  Future<void> signOut();
}
