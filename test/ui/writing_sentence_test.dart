import 'dart:async';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/data/google_translator.dart';
import 'package:diving_down/data/http.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;
import 'kanji_info_sheet_test.dart' show cover, toggleHide;
import 'writing_page_test.dart';

const book = '日本語を勉強します';

/// Escreve e toca o candidato [text], fechando a tradução que ele abre.
Future<void> write(WidgetTester tester, TargetPlatform platform, FakeWritingKit kit, String text) async {
  kit.online.answer = (_) => [text];
  await strokeAt(tester, platform);
  await tapCandidate(tester, text);
}

Finder get words => find.byKey(const ValueKey('writing-words'));

Finder inWords(Finder f) => find.descendant(of: words, matching: f);

/// O texto da tradução mostrada, ou nulo.
String? translation(WidgetTester tester) {
  final f = find.byKey(const ValueKey('writing-translation'));
  return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> backspace(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Apagar'));
  await tester.pumpAndSettle();
}

Future<List<WrittenSentence>> saved(AppDatabase db) => WritingHistoryService(db, WritingData.load().kanji).sentences();

void main() {
  setUp(resetPrefs);

  testWidgets('FRASE-01 linha da frase aparece', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);
      expect(sentenceLine(tester), isNull);

      await write(tester, platform, kit, '日本');

      expect(sentenceLine(tester), '日本');
      final line = tester.getRect(find.byKey(const ValueKey('writing-sentence')));
      expect(line.bottom, lessThanOrEqualTo(board(tester).top));
    });
  });

  testWidgets('FRASE-02 apagar tira o último caractere', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, '日本語');

      await backspace(tester);
      expect(sentenceLine(tester), '日本');

      // Caractere fora do BMP sai inteiro.
      await write(tester, platform, kit, '𠮟');
      expect(sentenceLine(tester), '日本𠮟');
      await backspace(tester);
      expect(sentenceLine(tester), '日本');
    });
  });

  testWidgets('FRASE-03 palavra por palavra com os quatro campos', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, '日本語を');
      await write(tester, platform, kit, '勉強します');

      expect(find.descendant(of: words, matching: find.byKey(const ValueKey('writing-word'))), findsNWidgets(4));
      for (final text in ['日本語', 'にほんご', 'nihongo', 'を', 'wo', '勉強', 'べんきょう', 'benkyou', 'estudo', 'します', '(する)', 'shimasu', 'fazer']) {
        expect(inWords(find.text(text)), findsWidgets, reason: text);
      }
      // As palavras vêm na ordem da frase.
      final xs = [for (final s in ['日本語', '勉強', 'します']) tester.getTopLeft(inWords(find.text(s)).first)];
      expect(xs[0].dx < xs[1].dx || xs[0].dy < xs[1].dy, isTrue);
      expect(xs[1].dx < xs[2].dx || xs[1].dy < xs[2].dy, isTrue);
    });
  });

  testWidgets('FRASE-05 palavra do JMdict marcada inglês na tela', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);
      // 経済 só está no JMdict; 勉強 está nas lições.
      await write(tester, platform, kit, '経済を勉強');

      expect(inWords(find.text('economy; finance; being economical (inglês)')), findsOneWidget);
      expect(inWords(find.text('estudo')), findsOneWidget);
      expect(inWords(find.textContaining('estudo (inglês)')), findsNothing);
      // O cartão de 勉強 não leva a marca em nenhum texto.
      final study = find.ancestor(of: inWords(find.text('estudo')), matching: find.byKey(const ValueKey('writing-word')));
      expect(study, findsOneWidget);
      expect(find.descendant(of: study, matching: find.textContaining('(inglês)')), findsNothing);
    });
  });

  testWidgets('FRASE-08 traduzir mostra a tradução no app', (tester) async {
    await onBoth(tester, (platform, db) async {
      final translator = FakeTranslator('Estudo japonês.');
      final kit = FakeWritingKit(translator: translator);
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, book);

      await tapText(tester, 'Traduzir frase');

      expect(translator.calls, [book]);
      expect(translation(tester), 'Estudo japonês.');
      final line = tester.getRect(find.byKey(const ValueKey('writing-sentence')));
      expect(tester.getRect(find.byKey(const ValueKey('writing-translation'))).top, greaterThan(line.bottom));
      expect(sentenceLine(tester), book);
    });
  });

  testWidgets('FRASE-09 traduzir desativado sem frase', (tester) async {
    await onBoth(tester, (platform, db) async {
      final translator = FakeTranslator();
      final kit = FakeWritingKit(translator: translator);
      await pumpWriting(tester, db, kit);
      expect(button(tester, 'Traduzir frase').onPressed, isNull);
      await tapText(tester, 'Traduzir frase');
      expect(translator.calls, isEmpty);

      await write(tester, platform, kit, '日');
      expect(button(tester, 'Traduzir frase').onPressed, isNotNull);

      await backspace(tester);
      expect(sentenceLine(tester), isNull);
      expect(button(tester, 'Traduzir frase').onPressed, isNull);
    });
  });

  testWidgets('FRASE-10 frase gravada sem duplicar', (tester) async {
    await onBoth(tester, (platform, db) async {
      var clock = DateTime(2026, 11, 22, 9);
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit, now: () => clock);
      await write(tester, platform, kit, book);

      await tapText(tester, 'Traduzir frase');
      expect([for (final s in await saved(db)) (s.body, s.savedAt)], [(book, DateTime(2026, 11, 22, 9))]);

      clock = DateTime(2026, 11, 22, 10);
      await tapText(tester, 'Traduzir frase');
      expect([for (final s in await saved(db)) (s.body, s.savedAt)], [(book, DateTime(2026, 11, 22, 10))]);

      clock = DateTime(2026, 11, 22, 11);
      await tapText(tester, 'Limpar frase');
      expect([for (final s in await saved(db)) (s.body, s.savedAt)], [(book, DateTime(2026, 11, 22, 11))]);

      clock = DateTime(2026, 11, 22, 12);
      await write(tester, platform, kit, '月');
      await tapText(tester, 'Limpar frase');
      expect([for (final s in await saved(db)) (s.body, s.savedAt)], [
        ('月', DateTime(2026, 11, 22, 12)),
        (book, DateTime(2026, 11, 22, 11)),
      ]);
    });
  });

  testWidgets('FRASE-11 limpar frase esvazia a linha', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, book);
      expect(words, findsOneWidget);

      await tapText(tester, 'Limpar frase');

      expect(sentenceLine(tester), isNull);
      expect(words, findsNothing);
      expect(find.text('Limpar frase'), findsNothing);
    });
  });

  testWidgets('FRASE-16 abrir no Google Tradutor com a frase', (tester) async {
    await onBoth(tester, (platform, db) async {
      final opened = <Uri>[];
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit, openUrl: (url) async {
        opened.add(url);
        return true;
      });
      await write(tester, platform, kit, book);

      await tapText(tester, 'Abrir no Google Tradutor');

      final url = opened.single;
      expect(url.host, 'translate.google.com');
      expect(url.queryParameters['sl'], 'ja');
      expect(url.queryParameters['tl'], 'pt');
      expect(url.queryParameters['text'], book);
      expect(find.text('Não foi possível abrir o tradutor.'), findsNothing);
    });
  });

  testWidgets('FRASE-17 frase mudada tira a tradução', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit(translator: FakeTranslator('Japão'));
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, '日本');
      await tapText(tester, 'Traduzir frase');
      expect(translation(tester), 'Japão');

      await write(tester, platform, kit, '語');
      expect(translation(tester), isNull);

      await tapText(tester, 'Traduzir frase');
      expect(translation(tester), 'Japão');
      await backspace(tester);
      expect(translation(tester), isNull);
    });
  });

  testWidgets('HIDE-05 esconder cobre o palavra por palavra', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, '勉強します');
      expect(inWords(find.text(cover)), findsNothing);

      await toggleHide(tester);

      // Duas palavras, cada uma com kana, romaji e significado cobertos; a escrita fica.
      expect(inWords(find.text(cover)), findsNWidgets(6));
      for (final text in ['べんきょう', 'benkyou', 'estudo', 'shimasu', 'fazer']) {
        expect(inWords(find.text(text)), findsNothing, reason: text);
      }
      expect(inWords(find.text('勉強')), findsOneWidget);
      expect(inWords(find.text('します')), findsOneWidget);

      await tester.tap(inWords(find.text(cover)).at(2));
      await tester.pumpAndSettle();
      expect(inWords(find.text('estudo')), findsOneWidget);
      expect(inWords(find.text(cover)), findsNWidgets(5));
    });
  });

  testWidgets('EDGE-04 tradução falha avisa e mantém a frase', (tester) async {
    await onBoth(tester, (platform, db) async {
      final failing = FakeTranslator()..fail = true;
      final kit = FakeWritingKit(translator: failing);
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, book);

      await tapText(tester, 'Traduzir frase');

      expect(find.text('Não foi possível traduzir agora. Confira a internet.'), findsOneWidget);
      expect(sentenceLine(tester), book);
      expect(find.text('Abrir no Google Tradutor'), findsOneWidget);
      expect(translation(tester), isNull);
    });

    // 10 s sem resposta do Google.
    await onBoth(tester, (platform, db) async {
      Future<HttpResult> silent(Uri url) => Completer<HttpResult>().future;
      final kit = FakeWritingKit(translator: GoogleTranslator(silent));
      await pumpWriting(tester, db, kit);
      await write(tester, platform, kit, book);

      await tester.tap(find.text('Traduzir frase'));
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('Não foi possível traduzir agora. Confira a internet.'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Não foi possível traduzir agora. Confira a internet.'), findsOneWidget);
      expect(sentenceLine(tester), book);
      expect(find.text('Abrir no Google Tradutor'), findsOneWidget);
    });
  });

  testWidgets('EDGE-06 falha ao abrir o tradutor avisa', (tester) async {
    await onBoth(tester, (platform, db) async {
      final kit = FakeWritingKit();
      await pumpWriting(tester, db, kit, openUrl: (_) async => false);
      await write(tester, platform, kit, book);

      await tapText(tester, 'Abrir no Google Tradutor');

      expect(find.text('Não foi possível abrir o tradutor.'), findsOneWidget);
      expect(sentenceLine(tester), book);
    });
  });
}
