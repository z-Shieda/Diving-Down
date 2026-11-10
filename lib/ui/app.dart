import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import 'decks_page.dart';
import 'settings_page.dart';

/// Raiz do app: abre na lista de decks, na língua escolhida.
class DivingDownApp extends StatelessWidget {
  const DivingDownApp({
    super.key,
    required this.db,
    required this.locale,
    required this.theme,
    this.files = const FilePickerDeckFiles(),
    this.now = DateTime.now,
  });

  final AppDatabase db;
  final LocaleController locale;
  final ThemeController theme;
  final DeckFiles files;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([locale, theme]),
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
        themeMode: theme.mode,
        locale: locale.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DecksPage(db: db, locale: locale, theme: theme, files: files, now: now),
      ),
    );
  }
}
