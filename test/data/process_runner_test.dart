import 'dart:io';

import 'package:diving_down/data/process_runner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tmp;

  setUp(() async => tmp = await Directory.systemTemp.createTemp('process_runner_test'));
  tearDown(() => tmp.delete(recursive: true));

  /// Um programa executável [name] na pasta [dir].
  Future<String> program(Directory dir, String name) async {
    await dir.create(recursive: true);
    final file = File('${dir.path}/$name');
    await file.writeAsString('#!/bin/sh\nexit 0\n');
    await Process.run('chmod', ['+x', file.path]);
    return file.path;
  }

  test('LNX-10 which acha o programa no PATH', () async {
    final first = Directory('${tmp.path}/a');
    final second = Directory('${tmp.path}/b');
    await first.create();
    final path = await program(second, 'open_jtalk');
    final runner = IoProcessRunner(environment: {'PATH': '${first.path}:${second.path}'});

    expect(await runner.which('open_jtalk'), path);
  });

  test('LNX-15 which sem o programa no PATH devolve nulo', () async {
    final bin = Directory('${tmp.path}/bin');
    await program(bin, 'aplay');
    // Arquivo sem permissão de execução não é programa.
    await File('${bin.path}/pw-play').writeAsString('não é programa');
    final runner = IoProcessRunner(environment: {'PATH': bin.path});

    expect(await runner.which('open_jtalk'), isNull);
    expect(await runner.which('pw-play'), isNull);
    expect(await IoProcessRunner(environment: {}).which('aplay'), isNull);
  });
}
