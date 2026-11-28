import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/sync/cloud_file.dart';
import '../domain/sync/sync_file.dart';

/// Token de acesso; `refresh: true` pede um novo (depois de um 401).
typedef DriveToken = Future<String> Function({bool refresh});

/// O arquivo de sincronização na `appDataFolder` do Google Drive (REST v3, design "Google Drive").
class DriveCloudFile implements CloudFile {
  /// [timeout] vale para os cabeçalhos e para cada espera entre pedaços do corpo (ERR-01).
  DriveCloudFile(this._client, this._token, {this.timeout = const Duration(seconds: 60)});

  static const fileName = 'diving_down_sync.json';
  static const _api = 'https://www.googleapis.com/drive/v3/files';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3/files';

  final http.Client _client;
  final DriveToken _token;
  final Duration timeout;

  @override
  Future<List<CloudStat>> stat() async {
    final url = Uri.parse(_api).replace(queryParameters: {
      'spaces': 'appDataFolder',
      'q': "name='$fileName' and trashed=false",
      'fields': 'files(id,version,createdTime,size)',
    });
    final body = await _json(() => http.Request('GET', url));
    return [
      for (final f in (body['files'] as List? ?? const []).cast<Map<String, dynamic>>())
        CloudStat(
          id: f['id'] as String,
          version: _int(f['version']),
          createdTime: DateTime.parse(f['createdTime'] as String),
          size: _int(f['size']),
        ),
    ];
  }

  @override
  Future<List<int>> download(String id) async {
    final response = await _send(() => http.Request('GET', Uri.parse('$_api/$id?alt=media')));
    final bytes = <int>[];
    try {
      await for (final chunk in response.stream.timeout(timeout)) {
        bytes.addAll(chunk);
        // ERR-10: para de baixar ao passar do limite.
        if (bytes.length > syncFileMaxBytes) throw SyncFileError.damaged;
      }
    } on SyncFileError {
      rethrow;
    } on Exception {
      throw const CloudError(CloudErrorKind.offline);
    }
    return bytes;
  }

  @override
  Future<CloudVersion> create(List<int> bytes) async {
    const boundary = 'diving_down_sync_boundary';
    final metadata = jsonEncode({
      'name': fileName,
      'parents': ['appDataFolder'],
    });
    final body = <int>[
      ...utf8.encode('--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n$metadata\r\n'
          '--$boundary\r\nContent-Type: application/json\r\n\r\n'),
      ...bytes,
      ...utf8.encode('\r\n--$boundary--'),
    ];
    final url = Uri.parse('$_upload?uploadType=multipart&fields=id,version');
    return _version(await _json(() => http.Request('POST', url)
      ..headers['Content-Type'] = 'multipart/related; boundary=$boundary'
      ..bodyBytes = body));
  }

  @override
  Future<CloudVersion> update(String id, List<int> bytes) async {
    final url = Uri.parse('$_upload/$id?uploadType=media&fields=id,version');
    return _version(await _json(() => http.Request('PATCH', url)
      ..headers['Content-Type'] = 'application/json'
      ..bodyBytes = bytes));
  }

  @override
  Future<void> delete(String id) async {
    final response = await _send(() => http.Request('DELETE', Uri.parse('$_api/$id')));
    await _body(response).drain<void>();
  }

  static CloudVersion _version(Map<String, dynamic> body) => (id: body['id'] as String, version: _int(body['version']));

  /// O Drive manda os números int64 como texto.
  static int _int(Object? v) => v is num ? v.toInt() : int.parse(v as String);

  Future<Map<String, dynamic>> _json(http.Request Function() build) async {
    final response = await _send(build);
    try {
      return jsonDecode(await _body(response).bytesToString()) as Map<String, dynamic>;
    } on Exception {
      throw const CloudError(CloudErrorKind.offline);
    }
  }

  /// Envia com o token; 401 renova o token uma vez. Erros viram só o tipo (segurança, item 9).
  Future<http.StreamedResponse> _send(http.Request Function() build) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final request = build()..headers['Authorization'] = 'Bearer ${await _token(refresh: attempt > 0)}';
      final http.StreamedResponse response;
      try {
        response = await _client.send(request).timeout(timeout);
      } on SocketException {
        throw const CloudError(CloudErrorKind.offline);
      } on http.ClientException {
        throw const CloudError(CloudErrorKind.offline);
      } on TimeoutException {
        throw const CloudError(CloudErrorKind.offline);
      }
      final status = response.statusCode;
      if (status >= 200 && status < 300) return response;
      final text = await _body(response).bytesToString().catchError((_) => '');
      if (status == 401) continue;
      if (status == 403 && _reasons(text).contains('storageQuotaExceeded')) {
        throw const CloudError(CloudErrorKind.noSpace);
      }
      // 403 de limite, 429, 5xx e o resto: ERR-01.
      throw const CloudError(CloudErrorKind.offline);
    }
    throw const CloudError(CloudErrorKind.unauthorized);
  }

  /// O corpo com prazo entre pedaços: corpo parado vira `TimeoutException` (ERR-01).
  http.ByteStream _body(http.StreamedResponse response) => http.ByteStream(response.stream.timeout(timeout));

  static Set<String> _reasons(String body) {
    try {
      final error = (jsonDecode(body) as Map<String, dynamic>)['error'] as Map<String, dynamic>;
      return {
        for (final e in (error['errors'] as List? ?? const []).cast<Map<String, dynamic>>())
          if (e['reason'] is String) e['reason'] as String,
      };
    } on Object {
      return const {};
    }
  }
}
