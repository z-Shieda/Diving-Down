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
    this.files = const FilePickerDeckFiles(),
  });

  final AppDatabase db;
  final LocaleController locale;
  final DeckFiles files;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locale,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        locale: locale.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DecksPage(db: db, locale: locale, files: files),
      ),
    );
  }
}
