import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/drive_cloud_file.dart';
import 'package:diving_down/domain/sync/cloud_file.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final requests = <http.Request>[];
  var refreshes = 0;

  setUp(() {
    requests.clear();
    refreshes = 0;
  });

  Future<String> token({bool refresh = false}) async {
    if (refresh) refreshes++;
    return refresh ? 'token-novo' : 'token-velho';
  }

  DriveCloudFile drive(Future<http.Response> Function(http.Request r) handler) =>
      DriveCloudFile(MockClient((r) {
        requests.add(r);
        return handler(r);
      }), token);

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

  http.Response driveError(int status, String reason) => json({
        'error': {
          'code': status,
          'errors': [
            {'reason': reason, 'message': 'x'},
          ],
        },
      }, status);

  test('SYNC-08 stat procura o arquivo na appDataFolder', () async {
    final d = drive((_) async => json({
          'files': [
            {'id': 'abc', 'version': '7', 'createdTime': '2026-11-27T12:00:00.000Z', 'size': '1234'},
          ],
        }));

    final stats = await d.stat();

    final url = requests.single.url;
    expect(requests.single.method, 'GET');
    expect('${url.scheme}://${url.host}${url.path}', 'https://www.googleapis.com/drive/v3/files');
    expect(url.queryParameters, {
      'spaces': 'appDataFolder',
      'q': "name='diving_down_sync.json' and trashed=false",
      'fields': 'files(id,version,createdTime,size)',
    });
    expect(requests.single.headers['Authorization'], 'Bearer token-velho');
    expect(stats.single.id, 'abc');
    expect(stats.single.version, 7);
    expect(stats.single.createdTime, DateTime.utc(2026, 11, 27, 12));
    expect(stats.single.size, 1234);
  });

  test('SYNC-08 download baixa o conteúdo com alt=media', () async {
    final d = drive((_) async => http.Response.bytes(utf8.encode('{"tipo":"sincronizacao"}'), 200));

    final bytes = await d.download('abc');

    expect(requests.single.method, 'GET');
    expect(requests.single.url.toString(), 'https://www.googleapis.com/drive/v3/files/abc?alt=media');
    expect(utf8.decode(bytes), '{"tipo":"sincronizacao"}');
  });

  test('SYNC-08 create grava na appDataFolder com metadados e conteúdo', () async {
    final d = drive((_) async => json({'id': 'novo', 'version': '1'}));

    final written = await d.create(utf8.encode('{"a":1}'));

    final r = requests.single;
    expect(r.method, 'POST');
    expect(r.url.toString(), 'https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart&fields=id,version');
    expect(r.headers['Content-Type'], startsWith('multipart/related; boundary='));
    final body = utf8.decode(r.bodyBytes);
    expect(body, contains('{"name":"diving_down_sync.json","parents":["appDataFolder"]}'));
    expect(body, contains('{"a":1}'));
    expect(written.id, 'novo');
    expect(written.version, 1);
  });

  test('SYNC-08 update troca o conteúdo com PATCH e devolve a version nova', () async {
    final d = drive((_) async => json({'id': 'abc', 'version': '8'}));

    final written = await d.update('abc', utf8.encode('{"b":2}'));

    final r = requests.single;
    expect(r.method, 'PATCH');
    expect(r.url.toString(), 'https://www.googleapis.com/upload/drive/v3/files/abc?uploadType=media&fields=id,version');
    expect(utf8.decode(r.bodyBytes), '{"b":2}');
    expect(written.id, 'abc');
    expect(written.version, 8);
  });

  test('SYNC-08 delete apaga o duplicado', () async {
    final d = drive((_) async => http.Response('', 204));

    await d.delete('dup');

    expect(requests.single.method, 'DELETE');
    expect(requests.single.url.toString(), 'https://www.googleapis.com/drive/v3/files/dup');
  });

  test('ERR-01 Drive 401 renova o token uma vez e repete', () async {
    final d = drive((r) async => r.headers['Authorization'] == 'Bearer token-novo'
        ? json({'files': []})
        : http.Response('', 401));

    expect(await d.stat(), isEmpty);
    expect(refreshes, 1);
    expect(requests.map((r) => r.headers['Authorization']), ['Bearer token-velho', 'Bearer token-novo']);
  });

  test('ERR-01 Drive 401 de novo depois de renovar é acesso recusado', () async {
    final d = drive((_) async => http.Response('', 401));

    await expectLater(d.stat(), throwsA(isA<CloudError>().having((e) => e.kind, 'kind', CloudErrorKind.unauthorized)));
    expect(requests, hasLength(2));
  });

  test('ERR-06 Drive 403 storageQuotaExceeded é sem espaço', () async {
    final d = drive((_) async => driveError(403, 'storageQuotaExceeded'));

    await expectLater(
        d.update('abc', [1]), throwsA(isA<CloudError>().having((e) => e.kind, 'kind', CloudErrorKind.noSpace)));
  });

  Matcher offline() => throwsA(isA<CloudError>().having((e) => e.kind, 'kind', CloudErrorKind.offline));

  test('ERR-01 Drive 403 de limite de chamadas é sem conexão', () async {
    await expectLater(drive((_) async => driveError(403, 'rateLimitExceeded')).stat(), offline());
    await expectLater(drive((_) async => driveError(403, 'userRateLimitExceeded')).stat(), offline());
  });

  test('ERR-01 Drive 429 e 5xx são sem conexão', () async {
    await expectLater(drive((_) async => driveError(429, 'rateLimitExceeded')).stat(), offline());
    await expectLater(drive((_) async => http.Response('erro', 500)).stat(), offline());
    await expectLater(drive((_) async => http.Response('erro', 503)).download('abc'), offline());
  });

  test('ERR-01 Drive sem rede é sem conexão', () async {
    await expectLater(drive((_) async => throw const SocketException('sem rede')).stat(), offline());
    await expectLater(drive((_) async => throw http.ClientException('caiu')).create([1]), offline());
  });

  test('ERR-01 erro da Drive não carrega token nem corpo da resposta', () async {
    final d = drive((_) async => http.Response('{"segredo":"conteudo do arquivo"}', 500));
    try {
      await d.stat();
      fail('devia lançar');
    } on CloudError catch (e) {
      expect(e.toString(), 'CloudError(offline)');
    }
  });

  test('ERR-10 download para ao passar de 50 MB', () async {
    final chunk = List<int>.filled(1024 * 1024, 32);
    var sent = 0;
    final client = MockClient.streaming((request, _) async {
      Stream<List<int>> body() async* {
        for (var i = 0; i < 60; i++) {
          sent++;
          yield chunk;
        }
      }

      return http.StreamedResponse(body(), 200);
    });
    final d = DriveCloudFile(client, token);

    await expectLater(d.download('grande'), throwsA(SyncFileError.damaged));
    expect(sent, lessThan(60));
  });

  test('ERR-01 download que para no meio termina por tempo e é sem conexão', () async {
    // O servidor manda os cabeçalhos e um pedaço do corpo, e o resto nunca chega.
    final stalled = StreamController<List<int>>();
    addTearDown(stalled.close);
    final client = MockClient.streaming((request, _) async {
      stalled.add([123]);
      return http.StreamedResponse(stalled.stream, 200);
    });
    final d = DriveCloudFile(client, token, timeout: const Duration(milliseconds: 50));

    await expectLater(d.download('parado').timeout(const Duration(seconds: 5)), offline());
  });

  test('ERR-01 resposta da Drive que para no meio termina por tempo e é sem conexão', () async {
    final stalled = StreamController<List<int>>();
    addTearDown(stalled.close);
    final client = MockClient.streaming((request, _) async => http.StreamedResponse(stalled.stream, 200));
    final d = DriveCloudFile(client, token, timeout: const Duration(milliseconds: 50));

    await expectLater(d.stat().timeout(const Duration(seconds: 5)), offline());
  });
}
