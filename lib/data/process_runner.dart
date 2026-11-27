import 'dart:io';

/// Processo iniciado por [ProcessRunner.start]: o código de saída e o `kill`.
abstract class RunningProcess {
  Future<int> get exitCode;

  /// Pede o fim do processo; devolve se o sinal foi enviado.
  bool kill();
}

/// Programas e arquivos do sistema, injetados: o app usa [IoProcessRunner], os
/// testes usam um falso sem processo de verdade.
abstract class ProcessRunner {
  /// Roda [exe] até o fim e devolve o código de saída.
  Future<int> run(String exe, List<String> args);

  /// Inicia [exe] sem esperar o fim.
  Future<RunningProcess> start(String exe, List<String> args);

  /// Se o arquivo ou a pasta [path] existe.
  Future<bool> exists(String path);

  /// O caminho de [exe] no PATH, ou `null` se não há.
  Future<String?> which(String exe);

  /// Pasta temporária do app, para arquivos de trabalho.
  String get tempDir;

  /// Grava [text] em [path] (UTF-8), criando a pasta se faltar.
  Future<void> writeText(String path, String text);
}

class _IoRunningProcess implements RunningProcess {
  _IoRunningProcess(this._process) {
    // Sem ler a saída, o processo pode travar com o buffer cheio.
    _process.stdout.drain<void>();
    _process.stderr.drain<void>();
  }

  final Process _process;

  @override
  Future<int> get exitCode => _process.exitCode;

  @override
  bool kill() => _process.kill();
}

/// [ProcessRunner] de `dart:io`. [environment] troca as variáveis do sistema
/// (o PATH do [which]).
class IoProcessRunner implements ProcessRunner {
  IoProcessRunner({Map<String, String>? environment}) : _environment = environment ?? Platform.environment;

  final Map<String, String> _environment;

  @override
  Future<int> run(String exe, List<String> args) async => (await Process.run(exe, args)).exitCode;

  @override
  Future<RunningProcess> start(String exe, List<String> args) async =>
      _IoRunningProcess(await Process.start(exe, args));

  @override
  Future<bool> exists(String path) async => await FileSystemEntity.type(path) != FileSystemEntityType.notFound;

  @override
  Future<String?> which(String exe) async {
    for (final dir in (_environment['PATH'] ?? '').split(':')) {
      if (dir.isEmpty) continue;
      final file = File('$dir/$exe');
      if (!await file.exists()) continue;
      // Algum bit de execução (dono, grupo ou outros).
      if ((await file.stat()).mode & 0x49 != 0) return file.path;
    }
    return null;
  }

  @override
  String get tempDir => '${Directory.systemTemp.path}/diving_down';

  @override
  Future<void> writeText(String path, String text) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(text, flush: true);
  }
}
