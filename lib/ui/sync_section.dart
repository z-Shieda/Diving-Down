import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/sync/sync_controller.dart';
import '../domain/sync/sync_file.dart';
import '../l10n/app_localizations.dart';
import '../l10n/sync_messages.dart';
import 'decks_page.dart';

/// Configurações → Sincronização: gerar e ler o arquivo de sincronização, à mão.
class SyncSection extends StatefulWidget {
  const SyncSection({super.key, required this.controller, required this.files});

  final SyncController controller;

  /// O seletor de arquivos do sistema; os testes passam um falso.
  final DeckFiles files;

  @override
  State<SyncSection> createState() => _SyncSectionState();
}

class _SyncSectionState extends State<SyncSection> {
  /// O resultado da última ação, mostrado embaixo dos botões.
  String? _message;

  SyncController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _c.restore();
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    setState(() => _message = null);
    final text = await _c.exportFile();
    final saved = await widget.files.save(syncFileName, text);
    if (mounted && saved) setState(() => _message = l.syncExported);
  }

  Future<void> _import() async {
    final l = AppLocalizations.of(context);
    setState(() => _message = null);
    final file = await widget.files.open();
    if (file == null) return;
    final outcome = await _c.importFile(file.bytes);
    if (!mounted) return;
    setState(() => _message = switch (outcome.error) {
          final error? => syncErrorMessage(l, error),
          null => outcome.changed ? l.syncImported : l.syncImportedNothing,
        });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    // SYNC-04, ERR-09: data e hora no fuso do aparelho.
    String when(DateTime at) => DateFormat.yMd(locale).add_Hm().format(at.toLocal());
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final busy = _c.busy;
        final exported = _c.lastExportAt;
        final imported = _c.lastImportAt;
        final backup = _c.lastBackupAt;
        final message = _message;
        return Column(
          children: [
            ListTile(title: Text(l.syncTitle, style: Theme.of(context).textTheme.titleSmall)),
            ListTile(subtitle: Text(l.syncHelp)),
            ListTile(
              key: const ValueKey('sync-export'),
              leading: const Icon(Icons.upload_file),
              title: Text(l.syncExport),
              subtitle: exported == null ? null : Text(l.syncLastExport(when(exported))),
              enabled: !busy,
              onTap: _export,
            ),
            ListTile(
              key: const ValueKey('sync-import'),
              leading: const Icon(Icons.file_download_outlined),
              title: Text(l.syncImport),
              subtitle: imported == null ? null : Text(l.syncLastImport(when(imported))),
              enabled: !busy,
              onTap: _import,
            ),
            if (busy)
              ListTile(
                leading: const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                title: Text(l.syncRunning),
              ),
            if (message != null && !busy) ListTile(key: const ValueKey('sync-message'), title: Text(message)),
            if (backup != null) ListTile(title: Text(l.syncBackupSaved(when(backup)))),
          ],
        );
      },
    );
  }
}
