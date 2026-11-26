import 'dart:async';

import 'package:diving_down/data/notifier.dart';

/// Notifier dos testes: grava o que o app pediu, sem notificações do sistema.
class FakeNotifier implements Notifier {
  FakeNotifier({this.grant = true, this.launched = false});

  /// Resposta ao pedido de permissão.
  bool grant;

  /// O app abriu pela notificação.
  bool launched;

  /// Quando posto, `replaceAll` e `cancelAll` lançam este erro (plugin que falha).
  Object? error;

  /// Quantas vezes a permissão foi pedida.
  int permissionRequests = 0;

  /// Os horários agendados agora; vazio depois de `cancelAll`.
  List<DateTime> scheduled = [];

  String? title;
  String? body;

  /// Quantas vezes `cancelAll` foi chamado.
  int cancels = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<void> replaceAll(List<DateTime> times, {required String title, required String body}) async {
    if (error case final e?) throw e;
    scheduled = List.of(times);
    this.title = title;
    this.body = body;
  }

  @override
  Future<void> cancelAll() async {
    if (error case final e?) throw e;
    cancels++;
    scheduled = [];
  }

  @override
  Future<bool> launchedFromNotification() async => launched;

  final _taps = StreamController<void>.broadcast();

  /// A usuária toca a notificação com o app aberto.
  void tap() => _taps.add(null);

  @override
  Stream<void> get taps => _taps.stream;
}
