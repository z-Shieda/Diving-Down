import 'package:diving_down/domain/lessons/lesson_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'lessons_page_test.dart' show loadTestPack, openLessons;

/// O que o app copiou para a área de transferência e os links que tentou abrir.
class Outside {
  String? clipboard;
  final opened = <Uri>[];
}

/// Abre "Lições" com a área de transferência simulada e o abridor de links [opens].
/// [onOpen] roda no instante em que o app pede para abrir o link.
Future<Outside> openLessonsWith(WidgetTester tester, {bool opens = true, void Function()? onOpen}) async {
  final outside = Outside();
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      outside.clipboard = (call.arguments as Map)['text'] as String;
    }
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  await pumpApp(tester, openDb(), loadLessonPack: loadTestPack, openUrl: (url) async {
    outside.opened.add(url);
    onOpen?.call();
    return opens;
  });
  await openLessons(tester);
  return outside;
}

Future<void> chooseOption(WidgetTester tester, String option) async {
  await tester.tap(find.text('Gerar lição com Claude'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('GEN-01 tela oferece as três opções', (tester) async {
    final outside = await openLessonsWith(tester);

    await tester.tap(find.text('Gerar lição com Claude'));
    await tester.pumpAndSettle();

    expect(find.text('A partir de um PDF'), findsOneWidget);
    expect(find.text('Sobre um tema'), findsOneWidget);
    expect(find.text('A partir do meu progresso'), findsOneWidget);
    // Só abrir o menu não copia nem abre nada.
    expect(outside.clipboard, isNull);
    expect(outside.opened, isEmpty);
  });

  testWidgets('GEN-02 copia o prompt e abre o Claude', (tester) async {
    final outside = await openLessonsWith(tester);
    for (final (option, kind) in [
      ('A partir de um PDF', LessonPromptKind.pdf),
      ('Sobre um tema', LessonPromptKind.theme),
      ('A partir do meu progresso', LessonPromptKind.progress),
    ]) {
      outside.clipboard = null;
      outside.opened.clear();

      await chooseOption(tester, option);

      expect(outside.clipboard, LessonPrompts.forKind(kind), reason: option);
      expect(outside.opened, [Uri.parse('https://claude.ai/new')], reason: option);
      expect(find.text('A partir de um PDF'), findsNothing, reason: 'o menu fecha');
    }
    // Cada opção copia o seu prompt, não o mesmo texto.
    expect(
      {for (final k in LessonPromptKind.values) LessonPrompts.forKind(k)},
      hasLength(3),
    );
  });

  testWidgets('GEN-04 tela avisa prompt copiado', (tester) async {
    // No aparelho o app vai ao fundo quando o Claude abre: o aviso tem de já
    // estar na tela no instante em que o app pede para abrir o link.
    const copied = 'Prompt copiado. Cole no Claude e anexe o seu material.';
    bool? shownWhenOpening;
    await openLessonsWith(tester, onOpen: () => shownWhenOpening = find.text(copied).evaluate().isNotEmpty);

    await chooseOption(tester, 'Sobre um tema');

    expect(shownWhenOpening, isTrue);
    expect(find.text(copied), findsOneWidget);
    expect(find.text('Não foi possível abrir o Claude. O prompt está copiado.'), findsNothing);
  });

  testWidgets('GEN-05 tela avisa que o Claude não abriu', (tester) async {
    final outside = await openLessonsWith(tester, opens: false);

    await chooseOption(tester, 'A partir de um PDF');

    expect(find.text('Não foi possível abrir o Claude. O prompt está copiado.'), findsOneWidget);
    expect(find.text('Prompt copiado. Cole no Claude e anexe o seu material.'), findsNothing);
    expect(outside.clipboard, LessonPrompts.forKind(LessonPromptKind.pdf));
  });

  testWidgets('GEN-01 botão e menu cabem em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openLessonsWith(tester);

    expect(tester.getRect(find.text('Gerar lição com Claude')).right, lessThanOrEqualTo(360));
    await tester.tap(find.text('Gerar lição com Claude'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('A partir do meu progresso'))).brightness, Brightness.dark);
    expect(tester.getRect(find.text('A partir do meu progresso')).right, lessThanOrEqualTo(360));
  });
}
