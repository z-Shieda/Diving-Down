import 'package:flutter/foundation.dart';

/// IDs do cadastro do app no Google Cloud. Ficam fora do git (`google_ids.json`, segurança
/// item 11) e entram no build com `--dart-define-from-file=google_ids.json`.
class GoogleIds {
  const GoogleIds({this.desktopClientId = '', this.desktopClientSecret = '', this.webClientId = ''});

  /// Os valores do build; vazios quando o build não recebeu o arquivo.
  static const fromEnvironment = GoogleIds(
    desktopClientId: String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_ID'),
    desktopClientSecret: String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_SECRET'),
    webClientId: String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
  );

  /// Cliente "App para computador" (Windows e Linux).
  final String desktopClientId;
  final String desktopClientSecret;

  /// Cliente "Aplicativo da Web": o `serverClientId` do Android.
  final String webClientId;

  /// O login do Google tem os IDs de que precisa em [platform].
  bool availableOn(TargetPlatform platform) => platform == TargetPlatform.android
      ? webClientId.isNotEmpty
      : desktopClientId.isNotEmpty && desktopClientSecret.isNotEmpty;
}

/// As nuvens que a seção Sincronização oferece (CONN-07): sem os IDs, nenhuma.
List<String> availableClouds(GoogleIds ids, TargetPlatform platform) => [if (ids.availableOn(platform)) 'google'];
