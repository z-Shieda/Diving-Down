import 'dart:async';
import 'dart:io';

import 'package:diving_down/data/jtalk_speaker.dart';
import 'package:diving_down/data/process_runner.dart';

/// Processo falso: termina quando o teste manda ([finish]) ou ao ser morto.
class FakeProcess implements RunningProcess {
  FakeProcess(this._events, this.index);

  final List<String> _events;
  final int index;
  final _exit = Completer<int>();
  bool killed = false;

  @override
  Future<int> get exitCode => _exit.future;

  void finish(int code) {
    if (!_exit.isCompleted) _exit.complete(code);
  }

  @override
  bool kill() {
    killed = true;
    _events.add('kill #$index');
    finish(-15);
    return true;
  }
}

/// [ProcessRunner] dos testes: arquivos e programas de mentira, grava cada chamada.
class FakeProcessRunner implements ProcessRunner {
  FakeProcessRunner({Map<String, String>? programs, Set<String>? files})
      : programs = programs ?? Map.of(allPrograms),
        files = files ?? Set.of(allFiles);

  /// Open JTalk e os três tocadores no PATH.
  static const allPrograms = {
    'open_jtalk': '/usr/bin/open_jtalk',
    'pw-play': '/usr/bin/pw-play',
    'paplay': '/usr/bin/paplay',
    'aplay': '/usr/bin/aplay',
  };

  /// O dicionário e a voz instalados.
  static const allFiles = {JTalkPaths.dictionary, JTalkPaths.voice};

  /// Programas achados no PATH (nome → caminho).
  final Map<String, String> programs;

  /// Arquivos e pastas que existem.
  final Set<String> files;

  /// Código de saída de cada `run`.
  int runExit = 0;

  /// Quando posto, o próximo `run` espera por ele.
  Completer<int>? pendingRun;

  /// Quando posto, o próximo `start` espera por ele antes de devolver o processo.
  Completer<void>? pendingStart;

  /// `writeText` falha como numa pasta sem permissão (LNX-41).
  bool writeFails = false;

  /// Tudo na ordem: `run <exe>`, `start <exe>`, `kill #<n>`.
  final List<String> events = [];
  /// Cada chamada como `[exe, ...args]`.
  final List<List<String>> runs = [];
  final List<List<String>> starts = [];
  final List<FakeProcess> processes = [];
  final Map<String, String> written = {};

  @override
  Future<int> run(String exe, List<String> args) {
    events.add('run $exe');
    runs.add([exe, ...args]);
    final pending = pendingRun;
    if (pending != null) {
      pendingRun = null;
      return pending.future;
    }
    return Future.value(runExit);
  }

  @override
  Future<RunningProcess> start(String exe, List<String> args) async {
    events.add('start $exe');
    starts.add([exe, ...args]);
    final pending = pendingStart;
    if (pending != null) {
      pendingStart = null;
      await pending.future;
    }
    final process = FakeProcess(events, processes.length);
    processes.add(process);
    return process;
  }

  @override
  Future<bool> exists(String path) async => files.contains(path);

  @override
  Future<String?> which(String exe) async => programs[exe];

  @override
  String get tempDir => '/tmp/diving_down';

  @override
  Future<void> writeText(String path, String text) async {
    if (writeFails) throw FileSystemException('Permission denied', path);
    written[path] = text;
  }
}
