import 'dart:convert';
import 'dart:io';

/// Resposta HTTP: código e corpo em UTF-8.
class HttpResult {
  const HttpResult(this.status, this.body);

  final int status;
  final String body;
}

/// Funções HTTP injetadas: o app usa as de `dart:io`, os testes usam falsas com respostas
/// gravadas (sem rede).
typedef HttpPost = Future<HttpResult> Function(Uri url, String jsonBody);
typedef HttpGet = Future<HttpResult> Function(Uri url);

Future<HttpResult> ioPost(Uri url, String jsonBody) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(url);
    request.headers.contentType = ContentType.json;
    request.add(utf8.encode(jsonBody));
    final response = await request.close();
    return HttpResult(response.statusCode, await response.transform(utf8.decoder).join());
  } finally {
    client.close(force: true);
  }
}

Future<HttpResult> ioGet(Uri url) async {
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(url)).close();
    return HttpResult(response.statusCode, await response.transform(utf8.decoder).join());
  } finally {
    client.close(force: true);
  }
}
