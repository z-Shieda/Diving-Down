import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/jtalk_speaker.dart';
import '../data/last_lesson_store.dart';
import '../data/linux_hearer.dart';
import '../data/notifier.dart';
import '../data/stt_hearer.dart';
import '../data/tts_speaker.dart';
import '../data/win_hearer.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/speech/hearer.dart';
import '../domain/speech/speaker.dart';
import '../l10n/app_localizations.dart';
import 'app_sync.dart';
import 'data_revision.dart';
import 'decks_page.dart';
import 'hearer_scope.dart';
import 'home_shell.dart';
import 'lessons_page.dart';
import 'settings_page.dart';
import 'speech_scope.dart';
import 'studied_scope.dart';
import 'writing_page.dart';

/// O kanji grande usa a serifada japonesa do sistema, sem baixar fonte:
/// Yu Mincho no Windows, Noto Serif CJK JP no Linux, a serif do Android nos demais.
TextStyle kanjiSerif() => switch (defaultTargetPlatform) {
      TargetPlatform.windows =>
        const TextStyle(fontFamily: 'Yu Mincho', fontFamilyFallback: ['MS Mincho', 'serif']),
      TargetPlatform.linux => const TextStyle(fontFamily: 'Noto Serif CJK JP', fontFamilyFallback: ['serif']),
      _ => const TextStyle(fontFamily: 'serif'),
    };

/// Raiz do app: abre na aba Início (LOBBY-01), na língua escolhida.
class DivingDownApp extends StatelessWidget {
  DivingDownApp({
    super.key,
    required this.db,
    required this.locale,
    required this.theme,
    required this.reading,
    required this.writing,
    required this.lastLesson,
    required this.reminder,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadWriting = loadBundledWritingKit,
    this.files = const FilePickerDeckFiles(),
    this.readApkg = ApkgReader.readInIsolate,
    this.ankiImport,
    this.now = DateTime.now,
    this.random,
    this.openUrl = openExternalUrl,
    Speaker? speaker,
    Hearer? hearer,
    Notifier? notifier,
    AppSync? sync,
    this.onStudied,
  })  : notifier = notifier ?? LocalNotifier(),
        sync = sync ?? AppSync.forPlatform(db, defaultTargetPlatform),
        speaker = speaker ?? (defaultTargetPlatform == TargetPlatform.linux ? JTalkSpeaker() : TtsSpeaker()),
        hearer = hearer ??
            switch (defaultTargetPlatform) {
              TargetPlatform.windows => WinHearer(),
              TargetPlatform.linux => const LinuxHearer(),
              _ => SttHearer(),
            };

  final AppDatabase db;
  final LocaleController locale;
  final ThemeController theme;
  final ReadingSettings reading;

  /// "Esconder traduções" da escrita (HIDE-04).
  final WritingSettings writing;

  /// Os dados, o reconhecimento e a tradução da escrita (007); os testes passam falsos.
  final WritingKitLoader loadWriting;

  /// A última lição aberta, para o "Continuar" do Início (LOBBY-31).
  final LastLessonStore lastLesson;

  /// "Lembrete diário" do Android (LEMB-01, LEMB-11).
  final ReminderSettings reminder;

  /// Notificações do sistema (012); os testes passam um falso.
  final Notifier notifier;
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

  /// Sincronização com a nuvem (004); os testes passam falsos.
  final AppSync sync;

  /// Fim de revisão, lição ou atividade (SYNC-02); padrão: pede uma sincronização.
  final VoidCallback? onStudied;

  /// LOBBY-44 a LOBBY-47: papel e laranja, com as cores tiradas das capturas.
  static ColorScheme scheme(Brightness brightness) {
    final light = brightness == Brightness.light;
    Color pick(int day, int night) => Color(light ? day : night);
    final onSurface = pick(0xFF231F1A, 0xFFF7F1E8);
    final card = pick(0xFFFFFFFF, 0xFF241E18);
    return ColorScheme(
      brightness: brightness,
      primary: pick(0xFFC2410C, 0xFFEE7F3E),
      onPrimary: pick(0xFFFFFFFF, 0xFF1A1612),
      primaryContainer: pick(0xFFFBEDE3, 0xFF3A2A1E),
      onPrimaryContainer: pick(0xFF9A3412, 0xFFF59A62),
      secondary: pick(0xFF9A3412, 0xFFF59A62),
      onSecondary: pick(0xFFFFFFFF, 0xFF1A1612),
      secondaryContainer: pick(0xFFF3E9DA, 0xFF2C241C),
      onSecondaryContainer: onSurface,
      tertiary: pick(0xFF9A3412, 0xFFF59A62),
      onTertiary: pick(0xFFFFFFFF, 0xFF1A1612),
      error: pick(0xFFB3261E, 0xFFF2B8B5),
      onError: pick(0xFFFFFFFF, 0xFF601410),
      surface: pick(0xFFFBF7F0, 0xFF1A1612),
      onSurface: onSurface,
      onSurfaceVariant: pick(0xFF5C5246, 0xFFB9AC9A),
      surfaceContainerLowest: card,
      surfaceContainerLow: card,
      surfaceContainer: pick(0xFFEFE4D3, 0xFF3A3128),
      surfaceContainerHigh: pick(0xFFF3E9DA, 0xFF2C241C),
      surfaceContainerHighest: pick(0xFFEFE4D3, 0xFF3A3128),
      outline: pick(0xFFDCCAB1, 0xFF544536),
      outlineVariant: pick(0xFFEADFCF, 0xFF3A3128),
      inverseSurface: pick(0xFF2C241C, 0xFFF7F1E8),
      onInverseSurface: pick(0xFFF7F1E8, 0xFF231F1A),
      inversePrimary: pick(0xFFEE7F3E, 0xFFC2410C),
      surfaceTint: Colors.transparent,
    );
  }

  /// O tema claro ou escuro do app inteiro (LOBBY-44 a LOBBY-47).
  /// THEME-05: no escuro, o aviso de rodapé fica escuro em vez de invertido.
  static ThemeData themeFor(Brightness brightness) {
    final scheme = DivingDownApp.scheme(brightness);
    final light = brightness == Brightness.light;
    final navIdle = Color(light ? 0xFF4A4238 : 0xFFCDBFAC);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      progressIndicatorTheme: ProgressIndicatorThemeData(linearTrackColor: scheme.surfaceContainer),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(color: states.contains(WidgetState.selected) ? scheme.secondary : navIdle),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? TextStyle(
                  color: scheme.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  // O traço laranja sob a aba escolhida, como na captura do celular.
                  decoration: TextDecoration.underline,
                  decorationColor: scheme.secondary,
                  decorationThickness: 2.5,
                )
              : TextStyle(color: navIdle, fontSize: 12),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: Color(light ? 0xFFFBE3D2 : 0xFF3A2A1E),
        selectedIconTheme: IconThemeData(color: scheme.secondary),
        unselectedIconTheme: IconThemeData(color: navIdle),
        selectedLabelTextStyle: TextStyle(color: scheme.secondary, fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelTextStyle: TextStyle(color: navIdle, fontSize: 12),
      ),
      snackBarTheme: light
          ? null
          : SnackBarThemeData(
              backgroundColor: scheme.surfaceContainerHigh,
              contentTextStyle: TextStyle(color: scheme.onSurface),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([locale, theme]),
      builder: (context, _) => DataRevisionScope(
        sync: sync.controller,
        child: StudiedScope(
          onStudied: onStudied ?? sync.controller.request,
          child: SpeechScope(
            speaker: speaker,
            child: HearerScope(
              hearer: hearer,
              child: MaterialApp(
                onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
                theme: themeFor(Brightness.light),
                darkTheme: themeFor(Brightness.dark),
                themeMode: theme.mode,
                locale: locale.locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: HomeShell(
                  db: db,
                  locale: locale,
                  theme: theme,
                  reading: reading,
                  writing: writing,
                  lastLesson: lastLesson,
                  reminder: reminder,
                  notifier: notifier,
                  loadLessonPack: loadLessonPack,
                  loadWriting: loadWriting,
                  files: files,
                  readApkg: readApkg,
                  ankiImport: ankiImport,
                  now: now,
                  random: random,
                  openUrl: openUrl,
                  sync: sync,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
