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

      // Pasta com espaço, % e $ (F5): Exec entre aspas e escapado pela
      // especificação Desktop Entry, e o validador do sistema aceita.
      for (final (nome, exec) in [
        ('Meus Apps', (String c) => 'Exec="$c/bundle/diving_down"'),
        (r'a%b$c', (String c) => 'Exec="${c.replaceAll('%', '%%').replaceAll(r'$', r'\\$')}/bundle/diving_down"'),
      ]) {
        final outra = Directory('${tmp.path}/$nome/diving_down-linux-x64');
        await Directory('${outra.path}/bundle').create(recursive: true);
        await File('tool/linux/instalar.sh').copy('${outra.path}/instalar.sh');
        final outroHome = await Directory('${tmp.path}/home-$nome').create();
        final r = await Process.run('bash', ['instalar.sh'],
            workingDirectory: outra.path, environment: {'HOME': outroHome.path});
        expect(r.exitCode, 0, reason: '${r.stderr}');
        final arquivo = File('${outroHome.path}/.local/share/applications/diving-down.desktop');
        final c = outra.absolute.path;
        expect(arquivo.readAsLinesSync(), containsAll([exec(c), 'Icon=$c/diving-down.png']), reason: nome);
        if (File('/usr/bin/desktop-file-validate').existsSync()) {
          final v = await Process.run('desktop-file-validate', [arquivo.path]);
          expect(v.exitCode, 0, reason: '$nome: ${v.stdout}${v.stderr}');
        }
      }
    },
    // No Windows não há bash garantido.
    skip: !Platform.isLinux && !Platform.isMacOS,
  );
}
