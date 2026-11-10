import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import 'settings_page.dart';

/// Lista de decks.
class DecksPage extends StatelessWidget {
  const DecksPage({super.key, required this.db, required this.locale});

  final AppDatabase db;
  final LocaleController locale;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.decksTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l.settings,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsPage(locale: locale)),
            ),
          ),
        ],
      ),
    );
  }
}
