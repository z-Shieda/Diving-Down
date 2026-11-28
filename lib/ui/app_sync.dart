import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/auth_redirect.dart';
import '../data/database.dart';
import '../data/drive_cloud_file.dart';
import '../data/google_auth_android.dart';
import '../data/google_auth_desktop.dart';
import '../data/google_ids.dart';
import '../domain/sync/cloud_auth.dart';
import '../domain/sync/sync_backup.dart';
import '../domain/sync/sync_controller.dart';
import '../domain/sync/sync_service.dart';
import 'platform_kind.dart';

/// A sincronização do app (004): o login do Google de cada sistema e o arquivo no Drive.
class AppSync {
  AppSync({required this.controller, required this.auth, required this.clouds});

  /// Android: `google_sign_in`; Windows e Linux: `oauth2` com retorno local (CONN-09).
  factory AppSync.forPlatform(AppDatabase db, TargetPlatform platform,
      {GoogleIds ids = GoogleIds.fromEnvironment, http.Client? client}) {
    final web = client ?? _LazyClient();
    final CloudAuth auth;
    final DriveToken token;
    if (isDesktop(platform)) {
      final desktop = GoogleAuthDesktop(
        clientId: ids.desktopClientId,
        clientSecret: ids.desktopClientSecret,
        client: web,
        redirect: LoopbackRedirect(launch: (url) => launchUrl(url, mode: LaunchMode.externalApplication)),
      );
      auth = desktop;
      token = ({refresh = false}) => desktop.accessToken(refresh: refresh);
    } else {
      final android = GoogleAuthAndroid(serverClientId: ids.webClientId);
      auth = android;
      token = ({refresh = false}) => android.accessToken(refresh: refresh);
    }
    final service = SyncService(
      db,
      clouds: [CloudConnection(auth, DriveCloudFile(web, token))],
      backup: SyncBackup(db, getApplicationSupportDirectory),
    );
    return AppSync(
      controller: SyncController(db, service, auths: [auth]),
      auth: auth,
      clouds: availableClouds(ids, platform),
    );
  }

  final SyncController controller;
  final CloudAuth auth;

  /// As nuvens que a seção oferece (CONN-07).
  final List<String> clouds;

  /// "Cancelar" do login no PC; no Android a folha do sistema tem o próprio.
  VoidCallback? get cancelConnect => switch (auth) {
        final GoogleAuthDesktop desktop => desktop.cancel,
        _ => null,
      };
}

/// Só abre o `HttpClient` no primeiro pedido: abrir o app sem sincronizar não toca na rede.
class _LazyClient extends http.BaseClient {
  http.Client? _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => (_inner ??= http.Client()).send(request);

  @override
  void close() => _inner?.close();
}
