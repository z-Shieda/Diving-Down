import 'package:diving_down/domain/sync/cloud_auth.dart';

/// Login falso: guarda a "sessão" do aparelho em [stored] e conta as chamadas.
class FakeCloudAuth implements CloudAuth {
  FakeCloudAuth({this.cloud = 'google', this.email = 'estudante@gmail.com', this.token = 'ya29.token-secreto-123'});

  @override
  final String cloud;
  final String email;
  final String token;

  /// A conta guardada neste aparelho (o que [restore] devolve).
  CloudAccount? stored;

  /// Lançado por [signIn] (ex.: `AuthCancelled()`).
  Object? signInError;

  /// Lançado por [accessToken] (ex.: `AuthExpired()`).
  Object? tokenError;

  var signIns = 0;
  var signOuts = 0;
  var tokenCalls = 0;

  /// Já conectado neste aparelho.
  FakeCloudAuth signedIn() {
    stored = CloudAccount(email);
    return this;
  }

  @override
  Future<CloudAccount?> restore() async => stored;

  @override
  Future<CloudAccount> signIn() async {
    signIns++;
    final error = signInError;
    if (error != null) throw error;
    return stored = CloudAccount(email);
  }

  @override
  Future<String> accessToken() async {
    tokenCalls++;
    final error = tokenError;
    if (error != null) throw error;
    if (stored == null) throw const AuthExpired();
    return token;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    stored = null;
  }
}
