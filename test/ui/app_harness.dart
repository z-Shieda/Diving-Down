import 'dart:math';
import 'dart:typed_data';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/domain/anki/anki_collection.dart';
import 'package:diving_down/domain/anki/anki_import_service.dart';
import 'package:diving_down/domain/anki/apkg_reader.dart';
import 'package:diving_down/ui/app.dart';
import 'package:diving_down/domain/sync/manual_sync.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/lessons_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/writing_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_hearer.dart';
import '../support/fake_notifier.dart';
import '../support/fake_speaker.dart';
import '../support/navigation.dart';
import '../support/writing_fakes.dart';

/// Banco em memória, fechado no fim do teste.
AppDatabase openDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// Lê sem isolate: o relógio falso do teste de tela não espera por `Isolate.run`.
Future<AnkiCollection> readApkgHere(Uint8List bytes) async => ApkgReader.read(bytes);

/// Abre o app como na primeira vez, com o sistema em [system], e vai à aba
/// [startTab]: os testes anteriores ao lobby partem da lista de decks. Com
/// `null`, fica na aba em que o app abre.
Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  Locale system = const Locale('pt', 'BR'),
  DeckFiles files = const FilePickerDeckFiles(),
  LessonPackLoader loadLessonPack = loadBundledLessonPack,
  ApkgRead readApkg = readApkgHere,
  AnkiImportService? ankiImport,
  DateTime Function() now = DateTime.now,
  Random? random,
  UrlOpener openUrl = openExternalUrl,
  FakeSpeaker? speaker,
  FakeHearer? hearer,
  FakeNotifier? notifier,
  HomeTab? startTab = HomeTab.decks,
  WritingKitLoader? loadWriting,
  SyncController? sync,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(DivingDownApp(
    db: db,
    locale: LocaleController(prefs, system),
    theme: ThemeController(prefs),
    reading: ReadingSettings(prefs),
    writing: WritingSettings(prefs),
    lastLesson: LastLessonStore(db, prefs),
    reminder: ReminderSettings(prefs),
    notifier: notifier ?? FakeNotifier(),
    loadWriting: loadWriting ?? FakeWritingKit().load,
    loadLessonPack: loadLessonPack,
    files: files,
    readApkg: readApkg,
    ankiImport: ankiImport,
    now: now,
    random: random,
    openUrl: openUrl,
    speaker: speaker ?? FakeSpeaker(),
    hearer: hearer ?? FakeHearer(),
    sync: sync ?? SyncController(db, ManualSync(db)),
  ));
  await tester.pumpAndSettle();
  if (startTab != null) await openTab(tester, startTab);
}

/// Zera as configurações guardadas antes de cada teste.
void resetPrefs() => SharedPreferences.setMockInitialValues({});
