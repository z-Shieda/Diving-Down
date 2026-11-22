import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/kanji_info_sheet.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:diving_down/ui/writing_canvas.dart';
import 'package:diving_down/ui/writing_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_speaker.dart';
import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;
import 'writing_canvas_test.dart' show drawLine, painted;

/// Ponteiro de cada sistema: caneta no Windows, dedo no Android (AD-006).
PointerDeviceKind pointerOf(TargetPlatform platform) =>
    platform == TargetPlatform.windows ? PointerDeviceKind.stylus : PointerDeviceKind.touch;

/// Abre a aba Escrever sozinha, com o [kit] falso, em português.
Future<WritingSettings> pumpWriting(
  WidgetTester tester,
  AppDatabase db,
  FakeWritingKit kit, {
  DateTime Function()? now,
  FakeSpeaker? speaker,
  Future<bool> Function(Uri url)? openUrl,
  Size size = const Size(800, 1000),
  bool freshPrefs = true,
}) async {
  // Cada sistema do onBoth começa com as configurações zeradas.
  if (freshPrefs) resetPrefs();
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  final settings = WritingSettings(await SharedPreferences.getInstance());
  await tester.pumpWidget(SpeechScope(
    speaker: speaker ?? FakeSpeaker(),
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: WritingPage(
        db: db,
        settings: settings,
        loadKit: kit.load,
        now: now ?? DateTime.now,
        openUrl: openUrl ?? (_) async => true,
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return settings;
}

/// O retângulo do quadro.
Rect board(WidgetTester tester) => tester.getRect(find.byType(WritingCanvas));

/// Um traço horizontal na altura [y] (0 a 1) do quadro.
Future<void> strokeAt(WidgetTester tester, TargetPlatform platform, {double y = 0.5}) async {
  final r = board(tester);
  await drawLine(tester, Offset(r.left + r.width * 0.2, r.top + r.height * y),
      Offset(r.left + r.width * 0.8, r.top + r.height * y),
      kind: pointerOf(platform));
  await tester.pumpAndSettle();
}

/// Os textos dos candidatos, da esquerda para a direita.
List<String> candidates(WidgetTester tester) {
  final found = <(double, String)>[];
  for (var i = 0; i < 10; i++) {
    final f = find.byKey(ValueKey('candidate-$i'));
    if (f.evaluate().isEmpty) break;
    final text = tester.widget<Text>(find.descendant(of: f, matching: find.byType(Text))).data!;
    found.add((tester.getTopLeft(f).dx, text));
  }
  final byX = [...found]..sort((a, b) => a.$1.compareTo(b.$1));
  expect(byX, found, reason: 'candidatos fora da ordem na tela');
  return [for (final f in found) f.$2];
}

/// Toca o candidato [text] e deixa a tradução aberta.
Future<void> openCandidate(WidgetTester tester, String text) async {
  await tester.tap(find.descendant(of: find.byKey(const ValueKey('writing-candidates')), matching: find.text(text)));
  await tester.pumpAndSettle();
}

/// Fecha a tradução aberta, tocando fora dela.
Future<void> closeSheet(WidgetTester tester) async {
  expect(find.byType(KanjiInfoSheet), findsOneWidget);
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
  expect(find.byType(KanjiInfoSheet), findsNothing);
}

/// Toca o candidato [text] e fecha a tradução que ele abre.
Future<void> tapCandidate(WidgetTester tester, String text) async {
  await openCandidate(tester, text);
  await closeSheet(tester);
}

/// A frase mostrada na linha da frase, ou nulo sem frase.
String? sentenceLine(WidgetTester tester) {
  final f = find.byKey(const ValueKey('writing-sentence'));
  return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
}

ButtonStyleButton button(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>()).first);

void main() {
  setUp(resetPrefs);

  testWidgets('REC-01 aba Escrever abre com quadro vazio', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit());

      expect(find.byType(WritingCanvas), findsOneWidget);
      expect(painted(tester), isEmpty);
      expect(candidates(tester), isEmpty);
      expect(find.text('Sem internet: reconhecimento offline.'), findsNothing);
    });
  });

  testWidgets('REC-02 fim do traço mostra 5 candidatos em ordem', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);

      await strokeAt(tester, platform);

      expect(painted(tester), hasLength(1));
      expect(candidates(tester), ['日', '目', '白', '旧', '田']);
      expect(kit.online.calls.single.strokes, hasLength(1));
      // A tinta vai com o tamanho do quadro, em pixels lógicos.
      expect(kit.online.calls.single.width, closeTo(board(tester).width, 1));
      expect(kit.online.calls.single.height, closeTo(board(tester).height, 1));
    });
  });

  testWidgets('REC-04 desfazer traço recalcula candidatos', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit(
        candidates: (ink) => ink.strokes.length == 1 ? ['一', '十', '丶', '二', '三'] : ['二', '三', '工', '土', '上'],
      );
      await pumpWriting(tester, db, kit);
      await strokeAt(tester, platform, y: 0.3);
      await strokeAt(tester, platform, y: 0.7);
      expect(candidates(tester), ['二', '三', '工', '土', '上']);

      await tester.tap(find.text('Desfazer traço'));
      await tester.pumpAndSettle();

      expect(painted(tester), hasLength(1));
      expect(kit.online.calls.last.strokes, hasLength(1));
      expect(kit.online.calls.last.strokes.single.points.first.y, closeTo(board(tester).height * 0.3, 1));
      expect(candidates(tester), ['一', '十', '丶', '二', '三']);
    });
  });

  testWidgets('REC-16 Ctrl+Z desfaz o último traço', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit(
        candidates: (ink) => ink.strokes.length == 1 ? ['一', '十', '丶', '二', '三'] : ['二', '三', '工', '土', '上'],
      );
      await pumpWriting(tester, db, kit);
      await strokeAt(tester, platform, y: 0.3);
      await strokeAt(tester, platform, y: 0.7);
      expect(candidates(tester), ['二', '三', '工', '土', '上']);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(painted(tester), hasLength(1));
      expect(painted(tester).single.points.first.y, closeTo(board(tester).height * 0.3, 1));
      expect(candidates(tester), ['一', '十', '丶', '二', '三']);

      // Z sem Ctrl não desfaz.
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.pumpAndSettle();
      expect(painted(tester), hasLength(1));

      // O segundo Ctrl+Z esvazia o quadro e tira os candidatos.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(painted(tester), isEmpty);
      expect(candidates(tester), isEmpty);
    });
  });

  testWidgets('REC-05 desfazer último traço e limpar esvaziam o quadro', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);

      await strokeAt(tester, platform);
      await tester.tap(find.text('Desfazer traço'));
      await tester.pumpAndSettle();
      expect(painted(tester), isEmpty);
      expect(candidates(tester), isEmpty);
      expect(kit.online.calls, hasLength(1), reason: 'quadro vazio não pede candidatos');

      await strokeAt(tester, platform, y: 0.3);
      await strokeAt(tester, platform, y: 0.6);
      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();
      expect(painted(tester), isEmpty);
      expect(candidates(tester), isEmpty);
    });
  });

  testWidgets('REC-09 candidato tocado vai para o fim da frase', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit(candidates: (_) => ['日本', '日', '目']);
      await pumpWriting(tester, db, kit);
      expect(sentenceLine(tester), isNull);

      await strokeAt(tester, platform);
      await tapCandidate(tester, '日本');
      expect(sentenceLine(tester), '日本');
      expect(painted(tester), isEmpty);
      expect(candidates(tester), isEmpty);

      kit.online.answer = (_) => ['語', '話'];
      await strokeAt(tester, platform);
      await tapCandidate(tester, '語');
      expect(sentenceLine(tester), '日本語');
      expect(painted(tester), isEmpty);
    });
  });

  testWidgets('REC-12 erro ou 3 s sem resposta usa o offline com aviso', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      kit.online.error = Exception('HTTP 500');
      await pumpWriting(tester, db, kit);

      await strokeAt(tester, platform);
      expect(candidates(tester), ['月', '用', '円', '冂', '同']);
      expect(find.text('Sem internet: reconhecimento offline.'), findsOneWidget);

      // A internet volta: o aviso sai com os candidatos online.
      kit.online.error = null;
      await strokeAt(tester, platform, y: 0.7);
      expect(candidates(tester), ['日', '目', '白', '旧', '田']);
      expect(find.text('Sem internet: reconhecimento offline.'), findsNothing);

      // Sem resposta: nada antes de 3 s, o offline depois.
      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();
      kit.online.never = true;
      final r = board(tester);
      await drawLine(tester, r.center - const Offset(50, 0), r.center + const Offset(50, 0), kind: pointerOf(platform));
      await tester.pump(const Duration(milliseconds: 2900));
      expect(candidates(tester), isEmpty);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(candidates(tester), ['月', '用', '円', '冂', '同']);
      expect(find.text('Sem internet: reconhecimento offline.'), findsOneWidget);
    });
  });

  testWidgets('REC-14 resposta antiga é ignorada', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      kit.online.hold = true;
      await pumpWriting(tester, db, kit);

      await strokeAt(tester, platform, y: 0.3);
      await strokeAt(tester, platform, y: 0.7);
      kit.online.pending[1].complete(['二', '三']);
      await tester.pumpAndSettle();
      kit.online.pending[0].complete(['一', 'ー']);
      await tester.pumpAndSettle();

      expect(candidates(tester), ['二', '三']);
    });
  });

  testWidgets('HIST-01 candidato grava ou soma kanji no histórico', (tester) async {
    await onBoth(tester, (platform, db) async {
      var clock = DateTime(2026, 11, 22, 10);
      final kit = FakeWritingKit(candidates: (_) => ['日', '月曜', 'ひ']);
      await pumpWriting(tester, db, kit, now: () => clock);

      await strokeAt(tester, platform);
      await tapCandidate(tester, '日');
      clock = DateTime(2026, 11, 22, 11);
      await strokeAt(tester, platform);
      await tapCandidate(tester, '月曜');
      clock = DateTime(2026, 11, 22, 12);
      await strokeAt(tester, platform);
      await tapCandidate(tester, '日');
      await strokeAt(tester, platform);
      await tapCandidate(tester, 'ひ');

      final list = await WritingHistoryService(db, WritingData.load().kanji).list();
      expect([for (final e in list) (e.kanji, e.count, e.lastWrittenAt)], [
        ('日', 2, DateTime(2026, 11, 22, 12)),
        ('曜', 1, DateTime(2026, 11, 22, 11)),
        ('月', 1, DateTime(2026, 11, 22, 11)),
      ]);
    });
  });

  testWidgets('EDGE-01 desfazer desativado com quadro vazio', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit());
      expect(button(tester, 'Desfazer traço').onPressed, isNull);

      await tester.tap(find.text('Desfazer traço'));
      await tester.pumpAndSettle();
      expect(painted(tester), isEmpty);

      await strokeAt(tester, platform);
      expect(button(tester, 'Desfazer traço').onPressed, isNotNull);
    });
  });

  testWidgets('EDGE-03 traços demais ainda mostram 5', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit(candidates: (_) => ['龍', '驚', '鬱', '露', '響', '襲', '議', '護']);
      await pumpWriting(tester, db, kit);

      for (var i = 0; i < 35; i++) {
        await strokeAt(tester, platform, y: 0.05 + i * 0.025);
      }

      expect(painted(tester), hasLength(35));
      expect(kit.online.calls.last.strokes, hasLength(35));
      expect(candidates(tester), ['龍', '驚', '鬱', '露', '響']);
    });
  });
}
