import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'LNX-31 instalar.sh cria o atalho no menu',
    () async {
      final tmp = await Directory.systemTemp.createTemp('diving_down_pacote');
      addTearDown(() => tmp.delete(recursive: true));

      // Layout da pasta extraída do .tar.gz.
      final pasta = Directory('${tmp.path}/diving_down-linux-x64');
      await Directory('${pasta.path}/bundle').create(recursive: true);
      await File('${pasta.path}/bundle/diving_down').writeAsString('');
      await File('${pasta.path}/diving-down.png').writeAsString('');
      await File('tool/linux/instalar.sh').copy('${pasta.path}/instalar.sh');
      final home = await Directory('${tmp.path}/home').create();

      final result = await Process.run(
        'bash',
        ['instalar.sh'],
        workingDirectory: pasta.path,
        environment: {'HOME': home.path},
      );
      expect(result.exitCode, 0, reason: '${result.stderr}');

      final desktop =
          File('${home.path}/.local/share/applications/diving-down.desktop');
      expect(desktop.existsSync(), isTrue);
      final linhas = desktop.readAsLinesSync();
      final caminho = pasta.absolute.path;
      expect(linhas.first, '[Desktop Entry]');
      expect(linhas, contains('Type=Application'));
      expect(linhas, contains('Name=Diving Down'));
      expect(linhas, contains('Exec=$caminho/bundle/diving_down'));
      expect(linhas, contains('Icon=$caminho/diving-down.png'));
      expect(linhas, contains('Categories=Education;'));
      expect(linhas, contains('Terminal=false'));
      expect(result.stdout, contains(desktop.path));
    },
    // No Windows não há bash garantido.
    skip: !Platform.isLinux && !Platform.isMacOS,
  );
}
