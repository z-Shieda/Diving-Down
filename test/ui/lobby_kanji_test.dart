import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/kanji_of_day.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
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

/// Abre o Início no dia [day] e espera o catálogo real carregar.
Future<void> pumpLobbyOn(WidgetTester tester, AppDatabase db, DateTime day, {FakeSpeaker? speaker}) async {
  await pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack, now: () => day, speaker: speaker);
  await waitFor(tester, kanjiCard);
}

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
      final on = 'on ${k.on.join('・')}';
      final kun = 'kun ${k.kun.join('・')}';
      if (platform == TargetPlatform.windows) {
        expect(inCard('$on · $kun'), findsOneWidget);
      } else {
        expect(inCard(on), findsOneWidget);
        expect(inCard(kun), findsOneWidget);
      }
      expect(inCard('${k.example.writing} (${k.example.kana}) · ${k.example.translation}'), findsOneWidget);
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
}
