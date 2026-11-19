import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/last_lesson_store.dart';
import '../data/stt_hearer.dart';
import '../data/tts_speaker.dart';
import '../data/win_hearer.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/speech/hearer.dart';
import '../domain/speech/speaker.dart';
import '../l10n/app_localizations.dart';
import 'decks_page.dart';
import 'hearer_scope.dart';
import 'home_shell.dart';
import 'lessons_page.dart';
import 'settings_page.dart';
import 'speech_scope.dart';

/// Raiz do app: abre na aba Início (LOBBY-01), na língua escolhida.
class DivingDownApp extends StatelessWidget {
  DivingDownApp({
    super.key,
    required this.db,
    required this.locale,
    required this.theme,
    required this.reading,
    required this.lastLesson,
    this.loadLessonPack = loadBundledLessonPack,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
    this.openUrl = openExternalUrl,
    Speaker? speaker,
    Hearer? hearer,
  })  : speaker = speaker ?? TtsSpeaker(),
        hearer = hearer ??
            (defaultTargetPlatform == TargetPlatform.windows ? WinHearer() : SttHearer());

  final AppDatabase db;
  final LocaleController locale;
  final ThemeController theme;
  final ReadingSettings reading;

  /// A última lição aberta, para o "Continuar" do Início (LOBBY-31).
  final LastLessonStore lastLesson;
  final LessonPackLoader loadLessonPack;
  final DeckFiles files;
  final ApkgRead readApkg;
  final AnkiImportService? ankiImport;
  final DateTime Function() now;
  final Random? random;
  final UrlOpener openUrl;

  /// Fala em japonês (009); os testes passam um falso.
  final Speaker speaker;

  /// Ouve em japonês (010): canal próprio no Windows, `speech_to_text` no
  /// Android; os testes passam um falso.
  final Hearer hearer;

  /// THEME-05: o Material inverte a cor do aviso de rodapé; aqui ele fica escuro.
  static ThemeData _darkTheme() {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark);
    return ThemeData(
      colorScheme: scheme,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        contentTextStyle: TextStyle(color: scheme.onSurface),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([locale, theme]),
      builder: (context, _) => SpeechScope(
        speaker: speaker,
        child: HearerScope(
          hearer: hearer,
          child: MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: ThemeData(colorSchemeSeed: Colors.indigo),
            darkTheme: _darkTheme(),
            themeMode: theme.mode,
            locale: locale.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeShell(
              db: db,
              locale: locale,
              theme: theme,
              reading: reading,
              lastLesson: lastLesson,
              loadLessonPack: loadLessonPack,
              files: files,
              readApkg: readApkg,
              ankiImport: ankiImport,
              now: now,
              random: random,
              openUrl: openUrl,
            ),
          ),
        ),
      ),
    );
  }
}
