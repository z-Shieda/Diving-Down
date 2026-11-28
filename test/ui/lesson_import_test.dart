import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/ui/anki_import_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'anki_import_test.dart' show FakeApkgFiles, pick, kana;
import '../support/navigation.dart';
import 'app_harness.dart';
import 'import_export_test.dart' show rowCounts, tapImport;
import 'lessons_page_test.dart' show lessonFile, loadTestPack, openLessons, titlesOnScreen;

FakeApkgFiles jsonFile(String contents, {String name = 'licao.json'}) =>
    FakeApkgFiles(DeckFile(name, Uint8List.fromList(utf8.encode(contents))));

/// Lições importadas e palavras gravadas.
Future<(int, int)> lessonRows(AppDatabase db) async =>
    ((await db.select(db.lessons).get()).length, (await db.select(db.lessonWords).get()).length);

/// Deixa o aviso atual sumir para o próximo aparecer.
Future<void> waitSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

const packTitles = ['Lição 1 - Cumprimentos', 'Lição 2 - Números', 'Lição 3 - Tempo'];

void main() {
  setUp(resetPrefs);

  testWidgets('LFILE-01 tela importa lição', (tester) async {
    final db = openDb();
    await pumpApp(tester, db, loadLessonPack: loadTestPack, files: jsonFile(lessonFile('Do PDF da TUFS', 10)));

    await tapImport(tester);

    expect(find.text('Lição importada: Do PDF da TUFS'), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0), reason: 'lição não vira deck');
    expect(await lessonRows(db), (1, 10));

    await openLessons(tester);
    expect(titlesOnScreen(tester, [...packTitles, 'Do PDF da TUFS']), [...packTitles, 'Do PDF da TUFS']);
    final tile = find.ancestor(of: find.text('Do PDF da TUFS'), matching: find.byType(ListTile));
    expect(find.descendant(of: tile, matching: find.text('10 palavras')), findsOneWidget);
  });

  testWidgets('LFILE-02 tela recusa lição inválida', (tester) async {
    final db = openDb();
    final files = jsonFile(jsonEncode({
      'tipo': 'licao',
      'versao_formato': 2,
      'titulo': 'Nova',
      'idioma': 'ja',
      'palavras': [
        {'escrita': '水', 'kana': 'みず', 'traducao': 'água'},
      ],
    }));
    await pumpApp(tester, db, loadLessonPack: loadTestPack, files: files);

    await tapImport(tester);
    expect(find.text('Arquivo inválido: versão de formato desconhecida: 2'), findsOneWidget);
    await waitSnackBar(tester);

    files.toOpen = DeckFile('licao.json', Uint8List.fromList(utf8.encode(jsonEncode({
      'tipo': 'licao',
      'versao_formato': 1,
      'titulo': '  ',
      'idioma': 'ja',
      'palavras': [
        {'escrita': '水', 'kana': 'みず', 'traducao': 'água'},
      ],
    }))));
    await tapImport(tester);
    expect(find.text('Arquivo inválido: a lição não tem título'), findsOneWidget);

    expect(await lessonRows(db), (0, 0));
    expect(await rowCounts(db), (0, 0, 0));
    await openLessons(tester);
    expect(find.byType(ListTile), findsNWidgets(packTitles.length));
  });

  testWidgets('LFILE-03 tela diz a palavra inválida', (tester) async {
    final db = openDb();
    await pumpApp(tester, db,
        loadLessonPack: loadTestPack,
        files: jsonFile(jsonEncode({
          'tipo': 'licao',
          'versao_formato': 1,
          'titulo': 'Comida',
          'idioma': 'ja',
          'palavras': [
            {'escrita': '水', 'kana': 'みず', 'traducao': 'água'},
            {'escrita': 'ご飯', 'kana': 'ごはん'},
            {'escrita': '肉', 'kana': 'にく', 'traducao': 'carne'},
          ],
        })));

    await tapImport(tester);

    expect(find.text('Arquivo inválido: palavra 2 sem escrita, kana ou tradução'), findsOneWidget);
    expect(await lessonRows(db), (0, 0), reason: 'o arquivo inteiro é recusado');
  });

  testWidgets('LFILE-05 decks importam como antes', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final exported = await ExportService(db).exportDeck(deck.id);
    final files = jsonFile(exported, name: 'deck.json');
    await pumpApp(tester, db, loadLessonPack: loadTestPack, files: files);

    await tapImport(tester);

    expect(find.text('Deck importado: Japonês N5 (cópia)'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Japonês N5 (cópia)'), findsOneWidget);
    expect(await lessonRows(db), (0, 0));
    await waitSnackBar(tester);

    // Arquivo que não é JSON segue a recusa de deck de antes.
    files.toOpen = DeckFile('deck.json', Uint8List.fromList(utf8.encode('isto não é json {')));
    await tapImport(tester);
    expect(find.text('Arquivo inválido: o arquivo não é JSON'), findsOneWidget);
    await waitSnackBar(tester);

    // O .apkg continua abrindo a tela do Anki.
    files.toOpen = pick(kana).toOpen;
    await tapImport(tester);
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(await lessonRows(db), (0, 0));
  });

  testWidgets('CRED-01 tela de créditos mostra as fontes', (tester) async {
    final asset = jsonDecode(File('assets/lessons/pack_ja_v1.json').readAsStringSync()) as Map<String, Object?>;
    final sources = (asset['fontes'] as List).cast<Map<String, Object?>>();
    expect(sources, isNotEmpty);

    await pumpApp(tester, openDb());
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Créditos'), 100);
    await tester.ensureVisible(find.text('Créditos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créditos'));
    await tester.pump();
    // O asset é lido de verdade, fora do relógio falso.
    final firstName = sources.first['nome'] as String;
    for (var i = 0; i < 50 && find.text(firstName).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('O conteúdo das lições vem destas fontes abertas.'), findsOneWidget);
    for (final source in sources) {
      final tile = find.ancestor(of: find.text(source['nome'] as String), matching: find.byType(ListTile));
      expect(tile, findsOneWidget, reason: '${source['nome']}');
      expect(find.descendant(of: tile, matching: find.text('Licença: ${source['licenca']}')), findsOneWidget);
      expect(find.descendant(of: tile, matching: find.text('${source['site']}')), findsOneWidget);
    }
    expect(sources.map((s) => s['nome']), containsAll(['JMdict (EDRDG)', 'Tatoeba']));
  });
}
