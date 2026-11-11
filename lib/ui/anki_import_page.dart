import 'package:flutter/material.dart';

import '../domain/anki/anki_collection.dart';
import '../domain/anki/anki_import_service.dart';
import '../l10n/app_localizations.dart';

/// Tela de importação do Anki (ANKI-01).
class AnkiImportPage extends StatelessWidget {
  const AnkiImportPage({
    super.key,
    required this.collection,
    required this.previews,
    required this.service,
  });

  final AnkiCollection collection;
  final List<AnkiNoteTypePreview> previews;
  final AnkiImportService service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(AppLocalizations.of(context).ankiImportTitle)));
  }
}
