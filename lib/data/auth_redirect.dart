import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/sync/cloud_auth.dart';

/// Retorno do login do Google no PC: o navegador volta para um endereço deste aparelho.
abstract class AuthRedirect {
  /// Começa a escutar; devolve a URL de retorno (`http://127.0.0.1:<porta>`).
  Future<Uri> open();

  /// Abre [authorizeUrl] no navegador e espera o retorno; devolve o `code`.
  /// `state` diferente de [state], `error` (ex.: `access_denied`), tempo esgotado ou [cancel]
  /// lançam [AuthCancelled] (CONN-03).
  Future<String> waitFor(Uri authorizeUrl, {required String state});

  /// "Cancelar" na tela.
  void cancel();
}

/// Servidor local em `127.0.0.1`, porta sorteada (segurança, item 3).
class LoopbackRedirect implements AuthRedirect {
  LoopbackRedirect({required this.launch, this.timeout = const Duration(minutes: 5)});

  /// Abre o navegador (no app, `url_launcher`).
  final Future<void> Function(Uri url) launch;
  final Duration timeout;

  static const page = '<!doctype html><html><head><meta charset="utf-8"><title>Diving Down</title></head>'
      '<body style="font-family:sans-serif;text-align:center;margin-top:20vh">'
      '<h2>Pode voltar ao app.</h2><p>You can return to the app.</p></body></html>';

  HttpServer? _server;
  Completer<String>? _waiting;

  /// Onde o servidor escuta (só `127.0.0.1`), nulo se fechado.
  InternetAddress? get address => _server?.address;

  @override
  Future<Uri> open() async {
    await _close();
    final server = _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    return Uri.parse('http://127.0.0.1:${server.port}');
  }

  @override
  Future<String> waitFor(Uri authorizeUrl, {required String state}) async {
    final server = _server;
    if (server == null) throw StateError('open() antes de waitFor()');
    final waiting = _waiting = Completer<String>();
    final sub = server.listen((request) async {
      final params = request.uri.queryParameters;
      final isReturn = params.containsKey('code') || params.containsKey('error');
      request.response
        ..statusCode = isReturn ? HttpStatus.ok : HttpStatus.notFound
        ..headers.contentType = ContentType.html;
      if (isReturn) request.response.add(utf8.encode(page));
      await request.response.close();
      if (!isReturn || waiting.isCompleted) return;
      final code = params['code'];
      if (params['state'] != state || params.containsKey('error') || code == null) {
        waiting.completeError(const AuthCancelled());
      } else {
        waiting.complete(code);
      }
    });
    // Escuta antes de abrir o navegador: o retorno pode chegar durante o launch.
    final result = waiting.future.timeout(timeout, onTimeout: () => throw const AuthCancelled());
    // O erro pode chegar antes do await abaixo; ignore() só evita o aviso de erro sem dono.
    result.ignore();
    try {
      try {
        await launch(authorizeUrl);
      } on Exception {
        throw const AuthFailed();
      }
      return await result;
    } finally {
      await sub.cancel();
      await _close();
    }
  }

  @override
  void cancel() {
    final waiting = _waiting;
    if (waiting != null && !waiting.isCompleted) waiting.completeError(const AuthCancelled());
  }

  Future<void> _close() async {
    await _server?.close(force: true);
    _server = null;
  }
}
