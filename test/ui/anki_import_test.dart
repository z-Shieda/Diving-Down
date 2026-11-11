import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/anki/anki_collection.dart';
import 'package:diving_down/domain/anki/anki_import_service.dart';
import 'package:diving_down/domain/anki/apkg_reader.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/ui/anki_import_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/apkg_fixture.dart';
import 'app_harness.dart';
import 'import_export_test.dart' show rowCounts, tapImport;
import 'theme_test.dart' show expectDarkBackground;

/// Seletor simulado: [toOpen] é o arquivo escolhido.
class FakeApkgFiles implements DeckFiles {
  FakeApkgFiles(this.toOpen);

  DeckFile? toOpen;
  int opened = 0;

  @override
  Future<DeckFile?> open() async {
    opened++;
    return toOpen;
  }

  @override
  Future<bool> save(String fileName, String contents) async => false;
}

/// Um deck, um tipo de nota com três campos e duas notas.
const kana = ApkgData(
  noteTypes: [
    ApkgNoteType(10, 'Básico+', ['Kana', 'Romaji', 'Dica']),
  ],
  decks: [
    ApkgDeck(1, ['Tofugu', 'Hiragana']),
  ],
  notes: [
    ApkgNote(1000, 10, ['あ', 'a', 'ah']),
    ApkgNote(2000, 10, ['い', 'i', 'ee']),
  ],
  cards: [ApkgCard(1, 1000, 1), ApkgCard(2, 2000, 1)],
);

FakeApkgFiles pick(ApkgData data, {String name = 'All Decks.apkg'}) =>
    FakeApkgFiles(DeckFile(name, buildApkg(data, ApkgFormat.latest)));

void main() {
  setUp(resetPrefs);

  testWidgets('ANKI-01 escolher apkg abre a tela', (tester) async {
    final db = openDb();
    await pumpApp(tester, db, files: pick(kana));

    await tapImport(tester);

    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(find.text('Importar do Anki'), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('ANKI-01 extensão em maiúsculas também abre a tela', (tester) async {
    await pumpApp(tester, openDb(), files: pick(kana, name: 'DECK.APKG'));

    await tapImport(tester);

    expect(find.text('Importar do Anki'), findsOneWidget);
  });

  testWidgets('ANKI-05 tela recusa arquivo inválido', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final files = FakeApkgFiles(DeckFile('x.apkg', Uint8List.fromList(utf8.encode('não é zip'))));
    await pumpApp(tester, db, files: files);
    final before = await rowCounts(db);

    await tapImport(tester);

    expect(find.text('Arquivo inválido: o arquivo não é um pacote do Anki'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), before);

    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    files.toOpen = DeckFile('y.apkg', zipOf({'media': utf8.encode('{}')}));
    await tapImport(tester);

    expect(find.text('Arquivo inválido: o pacote não tem um banco do Anki'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), before);
  });

  testWidgets('ANKI-06 tela recusa arquivo sem cartões', (tester) async {
    final db = openDb();
    const onlyCloze = ApkgData(
      noteTypes: [
        ApkgNoteType(10, 'Cloze', ['Text', 'Extra'], cloze: true),
      ],
      decks: [
        ApkgDeck(1, ['Lacunas']),
      ],
      notes: [
        ApkgNote(1000, 10, ['{{c1::あ}}', '']),
      ],
      cards: [ApkgCard(1, 1000, 1)],
    );
    await pumpApp(tester, db, files: pick(onlyCloze));

    await tapImport(tester);

    expect(find.text('Arquivo inválido: nenhum cartão para importar'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('ANKI-07 json importa como antes', (tester) async {
    final db = openDb();
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final contents = await ExportService(db).exportDeck(deck.id);
    final files = FakeApkgFiles(DeckFile('deck.json', Uint8List.fromList(utf8.encode(contents))));
    await pumpApp(tester, db, files: files);

    await tapImport(tester);

    expect(find.byType(AnkiImportPage), findsNothing);
    expect(find.text('Deck importado: Japonês N5 (cópia)'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Japonês N5 (cópia)'), findsOneWidget);
    expect(await rowCounts(db), (2, 0, 0));
  });

  testWidgets('ANKI-07 outra extensão segue a regra do json', (tester) async {
    final db = openDb();
    final files = FakeApkgFiles(DeckFile('notas.txt', Uint8List.fromList(utf8.encode('texto'))));
    await pumpApp(tester, db, files: files);

    await tapImport(tester);

    expect(find.text('Arquivo inválido: o arquivo não é JSON'), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('MAP-01 tela mostra campos e exemplo', (tester) async {
    await openImport(tester, openDb(), twoTypesTwoNotes);

    expect(find.text('Básico+'), findsOneWidget);
    expect(find.text('Kana: あ'), findsOneWidget);
    // O exemplo é a primeira nota do tipo, não a última.
    expect(find.text('Kana: い'), findsNothing);
    expect(find.text('Romaji: a'), findsOneWidget);
    expect(find.text('Dica: ah'), findsOneWidget);
    await tester.ensureVisible(find.text('Vocab'));
    await tester.pumpAndSettle();
    expect(find.text('Word: 犬'), findsOneWidget);
    expect(find.text('Meaning: dog bold'), findsOneWidget);
    // Tipo só com notas de lacuna não tem cartões importáveis.
    expect(find.text('Lacunas'), findsNothing);
  });

  testWidgets('MAP-02 tela sugere os campos', (tester) async {
    await openImport(tester, openDb(), twoTypes);

    expectChosen('front', 10, 'Kana', others: ['Romaji', 'Dica', 'Nenhum']);
    expectChosen('back', 10, 'Romaji', others: ['Kana', 'Dica', 'Nenhum']);
    expectChosen('reading', 10, 'Dica', others: ['Kana', 'Romaji', 'Nenhum']);
    await tester.ensureVisible(selector('reading', 20));
    await tester.pumpAndSettle();
    expectChosen('front', 20, 'Word', others: ['Meaning', 'Nenhum']);
    expectChosen('back', 20, 'Meaning', others: ['Word', 'Nenhum']);
    expectChosen('reading', 20, 'Nenhum', others: ['Word', 'Meaning']);
  });

  testWidgets('MAP-03 confirmar usa os campos escolhidos', (tester) async {
    final db = openDb();
    await openImport(tester, db, kana);

    await choose(tester, 'front', 10, 'Dica');
    await choose(tester, 'back', 10, 'Kana');
    await choose(tester, 'reading', 10, 'Romaji');
    await tapText(tester, 'Japonês');
    await tapText(tester, 'Importar cartões');

    expect(find.byType(AnkiImportPage), findsNothing);
    final cards = await db.select(db.cards).get();
    expect(cards.map((c) => (c.front, c.back, c.reading)), [('ah', 'あ', 'a'), ('ee', 'い', 'i')]);
    final decks = await db.select(db.decks).get();
    expect(decks.map((d) => (d.name, d.language)), [('Tofugu - Hiragana', DeckLanguage.ja)]);
  });

  testWidgets('MAP-03 cada tipo de nota usa os próprios campos', (tester) async {
    final db = openDb();
    await openImport(tester, db, twoTypes);

    await choose(tester, 'front', 20, 'Meaning');
    await choose(tester, 'back', 20, 'Word');
    await tapText(tester, 'Inglês');
    await tapText(tester, 'Importar cartões');

    final cards = await db.select(db.cards).get();
    expect(cards.map((c) => (c.front, c.back, c.reading)), [
      ('あ', 'a', 'ah'),
      ('dog bold', '犬', null),
    ]);
    final decks = await db.select(db.decks).get();
    expect(decks.map((d) => d.language).toSet(), {DeckLanguage.en});
  });

  testWidgets('MAP-04 nenhum importa sem leitura', (tester) async {
    final db = openDb();
    await openImport(tester, db, kana);

    await choose(tester, 'reading', 10, 'Nenhum');
    await tapText(tester, 'Japonês');
    await tapText(tester, 'Importar cartões');

    final cards = await db.select(db.cards).get();
    expect(cards.map((c) => (c.front, c.back, c.reading)), [('あ', 'a', null), ('い', 'i', null)]);
  });

  testWidgets('MAP-05 tela exige Frente e Verso', (tester) async {
    final db = openDb();
    await openImport(tester, db, kana);
    await tapText(tester, 'Japonês');

    await choose(tester, 'front', 10, 'Nenhum');
    await tapText(tester, 'Importar cartões');

    expect(find.text('Escolha os campos de Frente e Verso.'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));

    await choose(tester, 'front', 10, 'Kana');
    await choose(tester, 'back', 10, 'Nenhum');
    await tapText(tester, 'Importar cartões');

    expect(find.text('Escolha os campos de Frente e Verso.'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('MAP-06 tela exige idioma', (tester) async {
    final db = openDb();
    await openImport(tester, db, kana);

    await tapText(tester, 'Importar cartões');

    expect(find.text('Escolha o idioma do deck.'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('MAP-07 cancelar não altera dados', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await openImport(tester, db, kana);
    final before = await rowCounts(db);

    await tapText(tester, 'Japonês');
    await choose(tester, 'reading', 10, 'Nenhum');
    await tapText(tester, 'Cancelar');

    expect(find.byType(AnkiImportPage), findsNothing);
    expect(find.text('Meus decks'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(await rowCounts(db), before);
    expect(before, (1, 0, 0));
  });

  testWidgets('ANKI-06 campos escolhidos vazios recusam na tela', (tester) async {
    final db = openDb();
    const noBack = ApkgData(
      noteTypes: [
        ApkgNoteType(10, 'Básico', ['Frente', 'Verso']),
      ],
      decks: [
        ApkgDeck(1, ['Deck']),
      ],
      notes: [
        ApkgNote(1000, 10, ['あ', '']),
      ],
      cards: [ApkgCard(1, 1000, 1)],
    );
    await openImport(tester, db, noBack);

    await tapText(tester, 'Japonês');
    await tapText(tester, 'Importar cartões');

    expect(find.text('Arquivo inválido: nenhum cartão para importar'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('MAP-01 tela cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = 'Nome de campo muito comprido ' * 4;
    final wide = ApkgData(
      noteTypes: [
        ApkgNoteType(10, 'Tipo de nota com um nome bem longo ' * 3, [long, 'Romaji', 'Dica']),
      ],
      decks: const [
        ApkgDeck(1, ['Deck']),
      ],
      notes: [
        ApkgNote(1000, 10, ['exemplo comprido ' * 20, 'a', 'ah']),
      ],
      cards: const [ApkgCard(1, 1000, 1)],
    );
    await openImport(tester, openDb(), wide);

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('Importar do Anki'))).brightness, Brightness.dark);
    expectDarkBackground(tester, find.text('Importar do Anki'), 'barra da importação');
    expectDarkBackground(tester, find.text('Romaji: a'), 'bloco do tipo de nota');
    expectDarkBackground(tester, find.text('Cancelar'), 'botões da importação');

    // Com o menu aberto o nome longo também não estoura.
    await tester.ensureVisible(selector('front', 10));
    await tester.pumpAndSettle();
    await tester.tap(selector('front', 10));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // O menu pinta o fundo com a `canvasColor` do tema, sem um Material próprio.
    expect(Theme.of(tester.element(find.text('Romaji').last)).canvasColor.computeLuminance(), lessThan(0.2));
  });

  testWidgets('IMP-02 mostra progresso e bloqueia', (tester) async {
    final db = openDb();
    final reading = Completer<void>();
    final service = HeldAnkiImportService(db);
    final files = pick(kana);
    await pumpApp(
      tester,
      db,
      files: files,
      ankiImport: service,
      readApkg: (bytes) async {
        await reading.future;
        return ApkgReader.read(bytes);
      },
    );

    // Lendo o arquivo: há indicador, e um segundo toque em Importar não abre outro.
    await tester.tap(find.byTooltip('Importar'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(find.byTooltip('Importar'), warnIfMissed: false);
    await tester.pump();
    expect(files.opened, 1);
    reading.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(AnkiImportPage), findsOneWidget);

    // Gravando: indicador, confirmar e cancelar desativados, e voltar não sai.
    await tapText(tester, 'Japonês');
    await tester.tap(find.text('Importar cartões'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Importando…'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Importar cartões')).onPressed, isNull);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Cancelar')).onPressed, isNull);
    await tester.tap(find.text('Importar cartões'), warnIfMissed: false);
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(await rowCounts(db), (0, 0, 0));

    service.hold.complete();
    await tester.pumpAndSettle();

    // Um deck só: o segundo toque não virou uma "(cópia)".
    expect(find.byType(AnkiImportPage), findsNothing);
    expect(await rowCounts(db), (1, 2, 0));
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('IMP-02 erro inesperado na leitura libera Importar', (tester) async {
    final db = openDb();
    await pumpApp(tester, db, files: pick(kana), readApkg: (_) async => throw StateError('disco cheio'));

    await tapImport(tester);

    expect(find.text('Não foi possível importar. Nenhum dado foi alterado.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.file_open)).onPressed, isNotNull);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('IMP-01 tela mostra erro de gravação e libera confirmar', (tester) async {
    final db = openDb();
    await pumpApp(tester, db, files: pick(kana), ankiImport: FailingAnkiImportService(db));
    await tapImport(tester);

    await tapText(tester, 'Japonês');
    await tapText(tester, 'Importar cartões');

    expect(find.text('Não foi possível importar. Nenhum dado foi alterado.'), findsOneWidget);
    expect(find.byType(AnkiImportPage), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Importar cartões')).onPressed, isNotNull);
    expect(await rowCounts(db), (0, 0, 0));
  });

  testWidgets('IMP-03 tela mostra resultado', (tester) async {
    final db = openDb();
    await openImport(tester, db, mixed);

    await tapText(tester, 'Japonês');
    await tapText(tester, 'Importar cartões');

    expect(find.byType(AnkiImportPage), findsNothing);
    expect(find.text('Importados: 2 cartões em 2 decks. Ignorados: 1.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Tofugu - Hiragana'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Tofugu - Dakuten'), findsOneWidget);
    expect(await rowCounts(db), (2, 2, 0));
  });

  testWidgets('IMP-03 resultado aparece em inglês', (tester) async {
    SharedPreferences.setMockInitialValues({'interface_language': 'en'});
    final db = openDb();
    await pumpApp(tester, db, files: pick(mixed));
    await tapImport(tester, tooltip: 'Import');

    await tapText(tester, 'Japanese');
    await tapText(tester, 'Import cards');

    expect(find.text('Imported: 2 cards in 2 decks. Ignored: 1.'), findsOneWidget);
  });
}

/// A gravação só começa quando o teste completa [hold].
class HeldAnkiImportService extends AnkiImportService {
  HeldAnkiImportService(super.db);

  final hold = Completer<void>();

  @override
  Future<AnkiImportResult> importWith(
    AnkiCollection collection,
    Map<int, AnkiFieldMapping> mapping,
    DeckLanguage? language,
  ) async {
    await hold.future;
    return super.importWith(collection, mapping, language);
  }
}

/// A gravação falha com um erro que não é de regra.
class FailingAnkiImportService extends AnkiImportService {
  FailingAnkiImportService(super.db);

  @override
  Future<AnkiImportResult> importWith(
    AnkiCollection collection,
    Map<int, AnkiFieldMapping> mapping,
    DeckLanguage? language,
  ) async =>
      throw StateError('disco cheio');
}

/// Dois decks com cartões e uma nota de lacuna, que fica de fora.
const mixed = ApkgData(
  noteTypes: [
    ApkgNoteType(10, 'Básico+', ['Kana', 'Romaji', 'Dica']),
    ApkgNoteType(30, 'Lacunas', ['Text', 'Extra'], cloze: true),
  ],
  decks: [
    ApkgDeck(1, ['Tofugu', 'Hiragana']),
    ApkgDeck(2, ['Tofugu', 'Dakuten']),
    ApkgDeck(3, ['Vazio']),
  ],
  notes: [
    ApkgNote(1000, 10, ['あ', 'a', 'ah']),
    ApkgNote(2000, 10, ['が', 'ga', 'gah']),
    ApkgNote(3000, 30, ['{{c1::x}}', '']),
  ],
  cards: [ApkgCard(1, 1000, 1), ApkgCard(2, 2000, 2), ApkgCard(3, 3000, 1)],
);

/// Dois tipos de nota importáveis e um só de lacunas.
const twoTypes = ApkgData(
  noteTypes: [
    ApkgNoteType(10, 'Básico+', ['Kana', 'Romaji', 'Dica']),
    ApkgNoteType(20, 'Vocab', ['Word', 'Meaning']),
    ApkgNoteType(30, 'Lacunas', ['Text', 'Extra'], cloze: true),
  ],
  decks: [
    ApkgDeck(1, ['Tofugu']),
  ],
  notes: [
    ApkgNote(1000, 10, ['あ', 'a', 'ah']),
    ApkgNote(2000, 20, ['犬', 'dog <b>bold</b>']),
    ApkgNote(3000, 30, ['{{c1::x}}', '']),
  ],
  cards: [ApkgCard(1, 1000, 1), ApkgCard(2, 2000, 1), ApkgCard(3, 3000, 1)],
);

/// [twoTypes] com uma segunda nota de "Básico+", criada depois da primeira.
const twoTypesTwoNotes = ApkgData(
  noteTypes: [
    ApkgNoteType(10, 'Básico+', ['Kana', 'Romaji', 'Dica']),
    ApkgNoteType(20, 'Vocab', ['Word', 'Meaning']),
    ApkgNoteType(30, 'Lacunas', ['Text', 'Extra'], cloze: true),
  ],
  decks: [
    ApkgDeck(1, ['Tofugu']),
  ],
  notes: [
    ApkgNote(1000, 10, ['あ', 'a', 'ah']),
    ApkgNote(1001, 10, ['い', 'i', 'ih']),
    ApkgNote(2000, 20, ['犬', 'dog <b>bold</b>']),
    ApkgNote(3000, 30, ['{{c1::x}}', '']),
  ],
  cards: [ApkgCard(1, 1000, 1), ApkgCard(4, 1001, 1), ApkgCard(2, 2000, 1), ApkgCard(3, 3000, 1)],
);

Future<void> openImport(WidgetTester tester, AppDatabase db, ApkgData data) async {
  await pumpApp(tester, db, files: pick(data));
  await tapImport(tester);
}

Finder selector(String role, int noteTypeId) => find.byKey(ValueKey('anki-$role-$noteTypeId'));

void expectChosen(String role, int noteTypeId, String chosen, {required List<String> others}) {
  expect(find.descendant(of: selector(role, noteTypeId), matching: find.text(chosen)), findsOneWidget);
  for (final other in others) {
    expect(find.descendant(of: selector(role, noteTypeId), matching: find.text(other)), findsNothing);
  }
}

/// Abre o seletor de [role] e toca em [option] no menu.
Future<void> choose(WidgetTester tester, String role, int noteTypeId, String option) async {
  await tester.ensureVisible(selector(role, noteTypeId));
  await tester.pumpAndSettle();
  await tester.tap(selector(role, noteTypeId));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}
