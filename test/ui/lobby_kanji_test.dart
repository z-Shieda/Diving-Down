import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/kanji_of_day.dart';
import 'package:diving_down/domain/lessons/romaji.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/ui/kanji_info_sheet.dart';
import 'package:diving_down/ui/lobby_kanji.dart';
import 'package:diving_down/ui/stroke_order_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'catalog_page_test.dart' show waitFor;
import 'home_shell_test.dart' show onBoth;
import 'lessons_page_test.dart' show loadTestPack;

final kanjiCard = find.byKey(const ValueKey('lobby-kanji'));

/// O texto [text] dentro do cartão do kanji do dia.
Finder inCard(String text) => find.descendant(of: kanjiCard, matching: find.text(text, findRichText: true));

/// Os kanji do deck kanji-basicos, lidos do asset real.
final List<KanjiEntry> basicKanji = Catalog.parse(File('assets/catalog/catalog_ja_v1.json').readAsStringSync())
    .decks
    .singleWhere((d) => d.id == 'kanji-basicos')
    .kanji;

/// O primeiro dia a partir de 18/11/2026 cujo kanji tem on, kun e exemplo
/// com leitura diferente da escrita: todos os campos aparecem no cartão.
DateTime dayWithAllFields() {
  for (var d = 0; d < 400; d++) {
    final day = DateTime(2026, 11, 18 + d, 10, 30);
    final k = KanjiOfDay.pick(basicKanji, day);
    if (k.on.isNotEmpty && k.kun.isNotEmpty && k.example.writing != k.example.kana) return day;
  }
  throw StateError('nenhum kanji com todos os campos');
}

/// O primeiro dia a partir de 18/11/2026 cujo kanji do dia é [kanji].
DateTime dayOf(String kanji) {
  for (var d = 0; d < 400; d++) {
    final day = DateTime(2026, 11, 18 + d, 10, 30);
    if (KanjiOfDay.pick(basicKanji, day).kanji == kanji) return day;
  }
  throw StateError('$kanji não aparece em 400 dias');
}

/// Abre o Início no dia [day] e espera o catálogo real carregar. A janela
/// tem o tamanho das capturas (390×844 no celular, 1280×800 no Windows) ou
/// [size]; o cartão é o largo só no Windows com 960 px ou mais.
Future<void> pumpLobbyOn(
  WidgetTester tester,
  AppDatabase db,
  DateTime day, {
  FakeSpeaker? speaker,
  Locale system = const Locale('pt', 'BR'),
  Size? size,
}) async {
  final windows = defaultTargetPlatform == TargetPlatform.windows;
  final view = size ?? (windows ? const Size(1280, 800) : const Size(390, 844));
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack, now: () => day, speaker: speaker, system: system);
  await waitFor(tester, kanjiCard);
  expect(tester.widget<LobbyKanji>(find.byType(LobbyKanji)).wide, windows && view.width >= 960);
}

/// Até 3 leituras com o romaji de cada uma e "…" quando há mais, como o cartão mostra (LOBBY-52).
String withRomaji(List<String> readings) =>
    [for (final r in readings.take(3)) '$r (${Romaji.fromKana(r)})'].join('・') + (readings.length > 3 ? '…' : '');

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-36 cartão do kanji do dia mostra os campos do catálogo', (tester) async {
    final day = dayWithAllFields();
    final k = KanjiOfDay.pick(basicKanji, day);
    await onBoth(tester, (platform, db) async {
      await pumpLobbyOn(tester, db, day);

      expect(inCard('KANJI DO DIA'), findsOneWidget);
      expect(inCard(k.kanji), findsOneWidget);
      expect(inCard(k.meaning), findsOneWidget);
      // Desde LOBBY-52, cada leitura vem com o romaji e o exemplo com a leitura em kana e romaji.
      expect(inCard('on ${withRomaji(k.on)}'), findsOneWidget);
      expect(inCard('kun ${withRomaji(k.kun)}'), findsOneWidget);
      expect(
        inCard('${k.example.writing} (${k.example.kana}, ${Romaji.fromKana(k.example.kana)}) · ${k.example.translation}'),
        findsOneWidget,
      );
    });
  });

  testWidgets('LOBBY-39 ouvir fala o exemplo do kanji', (tester) async {
    final day = dayWithAllFields();
    final k = KanjiOfDay.pick(basicKanji, day);
    await onBoth(tester, (platform, db) async {
      final speaker = FakeSpeaker();
      await pumpLobbyOn(tester, db, day, speaker: speaker);

      final listen = find.descendant(of: kanjiCard, matching: find.byKey(const Key('listen-normal')));
      expect(listen, findsOneWidget);
      await tester.tap(listen);
      await tester.pumpAndSettle();

      expect(speaker.calls.map((c) => (c.text, c.slow)), [(k.example.kana, false)]);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  testWidgets('LOBBY-42 sem voz japonesa mostra o aviso', (tester) async {
    final day = dayWithAllFields();
    await onBoth(tester, (platform, db) async {
      final speaker = FakeSpeaker()..result = SpeakResult.noJapaneseVoice;
      await pumpLobbyOn(tester, db, day, speaker: speaker);

      await tester.tap(find.descendant(of: kanjiCard, matching: find.byKey(const Key('listen-normal'))));
      await tester.pumpAndSettle();

      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(of: dialog, matching: find.text('A voz em japonês não está instalada neste aparelho.')),
        findsOneWidget,
      );
      final steps = platform == TargetPlatform.windows
          ? 'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês'
          : 'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
              '⚙ do mecanismo > Instalar dados de voz > Japonês';
      expect(find.descendant(of: dialog, matching: find.text(steps)), findsOneWidget);
    });
  });

  testWidgets('LOBBY-52 cartão do kanji do dia com rótulos e romaji', (tester) async {
    // 日 no catálogo: significado "dia; sol", on ニチ・ジツ, kun ひ・か, exemplo 今日 (きょう) "hoje".
    final day = dayOf('日');
    await onBoth(tester, (platform, db) async {
      await pumpLobbyOn(tester, db, day);

      expect(inCard('Significado'), findsOneWidget);
      expect(inCard('dia; sol'), findsOneWidget);
      expect(inCard('Leitura'), findsOneWidget);
      expect(inCard('on ニチ (nichi)・ジツ (jitsu)'), findsOneWidget);
      expect(inCard('kun ひ (hi)・か (ka)'), findsOneWidget);
      expect(inCard('Palavra de exemplo'), findsOneWidget);
      expect(inCard('今日 (きょう, kyou) · hoje'), findsOneWidget);
      // Os rótulos ficam na ordem do cartão: significado, leitura, exemplo.
      final y = [for (final t in ['Significado', 'Leitura', 'Palavra de exemplo']) tester.getTopLeft(inCard(t)).dy];
      expect(y[0] < y[1] && y[1] < y[2], isTrue, reason: '$y');
    });

    // Com mais de 3 leituras, as 3 primeiras e "…" (上: 11 kun no catálogo); a ficha mostra todas.
    await onBoth(tester, (platform, db) async {
      await pumpLobbyOn(tester, db, dayOf('上'));

      expect(inCard('on ジョウ (jou)・ショウ (shou)・シャン (shan)'), findsOneWidget);
      expect(inCard('kun うえ (ue)・うわ (uwa)・かみ (kami)…'), findsOneWidget);
    });

    // Janela estreita (800×600): o Windows usa o cartão do celular, com os mesmos rótulos.
    await onBoth(tester, (platform, db) async {
      await pumpLobbyOn(tester, db, day, size: const Size(800, 600));

      expect(inCard('Significado'), findsOneWidget);
      expect(inCard('Leitura'), findsOneWidget);
      expect(inCard('on ニチ (nichi)・ジツ (jitsu)'), findsOneWidget);
      expect(inCard('Palavra de exemplo'), findsOneWidget);
      expect(inCard('今日 (きょう, kyou) · hoje'), findsOneWidget);
    });

    // Em inglês, os rótulos em inglês.
    await onBoth(tester, (platform, db) async {
      await pumpLobbyOn(tester, db, day, system: const Locale('en', 'US'));

      expect(inCard('Meaning'), findsOneWidget);
      expect(inCard('Reading'), findsOneWidget);
      expect(inCard('Example word'), findsOneWidget);
      expect(inCard('Significado'), findsNothing);
      expect(inCard('Leitura'), findsNothing);
      expect(inCard('Palavra de exemplo'), findsNothing);
      expect(inCard('on ニチ (nichi)・ジツ (jitsu)'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-53 tocar no kanji do dia abre a ficha', (tester) async {
    final day = dayOf('日');
    final info = WritingData.load().kanji.lookup('日')!;
    await onBoth(tester, (platform, db) async {
      await pumpLobbyOn(tester, db, day);
      expect(find.byType(KanjiInfoSheet), findsNothing);

      final glyph = find.byKey(const ValueKey('lobby-kanji-glyph'));
      await tester.ensureVisible(glyph);
      await tester.pumpAndSettle();
      await tester.tap(glyph);
      await tester.pumpAndSettle();

      // A ficha da aba Escrever, com o kanji do dia.
      final sheet = find.byType(KanjiInfoSheet);
      expect(sheet, findsOneWidget);
      Finder inSheet(String text) => find.descendant(of: sheet, matching: find.text(text));
      expect(tester.widget<Text>(find.descendant(of: sheet, matching: find.byKey(const ValueKey('info-character')))).data, '日');
      expect(inSheet('Leituras em kana'), findsOneWidget);
      expect(inSheet('ニチ、ジツ'), findsOneWidget);
      expect(inSheet('Leituras em romaji'), findsOneWidget);
      expect(inSheet('nichi, jitsu'), findsOneWidget);
      expect(inSheet('Significado'), findsOneWidget);
      expect(inSheet(info.meaningPt), findsOneWidget);
      expect(info.meaningPt, contains('dia'));

      // O "Ordem dos traços" da ficha abre a animação do kanji.
      await tester.tap(find.descendant(of: sheet, matching: find.text('Ordem dos traços')));
      await tester.pumpAndSettle();
      expect(find.byType(StrokeOrderPage), findsOneWidget);
    });
  });
}
