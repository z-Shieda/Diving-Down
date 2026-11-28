import 'package:diving_down/data/google_auth_android.dart';
import 'package:diving_down/domain/sync/cloud_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

class _FakePlugin implements GoogleSignInPort {
  final calls = <String>[];
  String? serverClientId;
  String? session;
  Object? authenticateError;
  String? silentToken = 'ya29.android';

  @override
  Future<void> initialize({required String serverClientId}) async {
    calls.add('initialize');
    this.serverClientId = serverClientId;
  }

  @override
  Future<String> authenticate() async {
    calls.add('authenticate');
    final e = authenticateError;
    if (e != null) throw e;
    return session = 'estudante@gmail.com';
  }

  @override
  Future<String?> attemptLightweightAuthentication() async {
    calls.add('lightweight');
    return session;
  }

  @override
  Future<String> authorizeScopes(List<String> scopes) async {
    calls.add('authorizeScopes:${scopes.join(',')}');
    return 'ya29.android';
  }

  @override
  Future<String?> authorizationForScopes(List<String> scopes) async {
    calls.add('authorizationForScopes:${scopes.join(',')}');
    return silentToken;
  }

  @override
  Future<void> clearAuthorizationToken(String accessToken) async => calls.add('clear:$accessToken');

  @override
  Future<void> disconnect() async {
    calls.add('disconnect');
    session = null;
  }
}

void main() {
  late _FakePlugin plugin;
  setUp(() => plugin = _FakePlugin());

  GoogleAuthAndroid auth() => GoogleAuthAndroid(serverClientId: 'id-web.apps.googleusercontent.com', plugin: plugin);

  test('CONN-01 Android abre a folha de contas e pede só drive.appdata', () async {
    final account = await auth().signIn();

    expect(plugin.serverClientId, 'id-web.apps.googleusercontent.com');
    expect(plugin.calls,
        ['initialize', 'authenticate', 'authorizeScopes:https://www.googleapis.com/auth/drive.appdata']);
    expect(account.email, 'estudante@gmail.com');
  });

  test('CONN-03 Android cancelado é AuthCancelled', () async {
    plugin.authenticateError = const GoogleSignInException(code: GoogleSignInExceptionCode.canceled);

    await expectLater(auth().signIn(), throwsA(isA<AuthCancelled>()));
  });

  test('CONN-03 Android com erro de configuração é AuthFailed', () async {
    plugin.authenticateError = const GoogleSignInException(code: GoogleSignInExceptionCode.clientConfigurationError);

    await expectLater(auth().signIn(), throwsA(isA<AuthFailed>()));
  });

  test('CONN-05 Android reabre com a sessão guardada sem login', () async {
    plugin.session = 'estudante@gmail.com';

    final account = await auth().restore();

    expect(account!.email, 'estudante@gmail.com');
    expect(plugin.calls, ['initialize', 'lightweight']);
  });

  test('CONN-05 Android sem sessão guardada não restaura conta', () async {
    expect(await auth().restore(), isNull);
  });

  test('CONN-06 Android sem autorização silenciosa é acesso expirado', () async {
    plugin.silentToken = null;

    await expectLater(auth().accessToken(), throwsA(isA<AuthExpired>()));
  });

  test('CONN-06 Android token silencioso e renovação esquecem o token recusado', () async {
    final a = auth();
    expect(await a.accessToken(), 'ya29.android');

    plugin.silentToken = 'ya29.novo';
    expect(await a.accessToken(refresh: true), 'ya29.novo');
    expect(plugin.calls, contains('clear:ya29.android'));
  });

  test('CONN-04 Android desconectar chama disconnect', () async {
    final a = auth();
    await a.signIn();

    await a.signOut();

    expect(plugin.calls.last, 'disconnect');
    expect(await a.restore(), isNull);
  });
}
