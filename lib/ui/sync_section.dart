import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/sync/sync_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/sync_messages.dart';

/// Configurações → Sincronização (design "Seção Sincronização").
class SyncSection extends StatefulWidget {
  const SyncSection({super.key, required this.controller, required this.clouds, this.cancelConnect});

  final SyncController controller;

  /// As nuvens disponíveis neste app (`availableClouds`, CONN-07).
  final List<String> clouds;

  /// "Cancelar" enquanto o login do PC espera o navegador; nulo onde não há (Android).
  final VoidCallback? cancelConnect;

  @override
  State<SyncSection> createState() => _SyncSectionState();
}

class _SyncSectionState extends State<SyncSection> {
  var _connecting = false;
  var _connectFailed = false;
  var _done = false;

  SyncController get _c => widget.controller;

  Future<void> _connect(String cloud) async {
    setState(() {
      _connecting = true;
      _connectFailed = false;
      _done = false;
    });
    final ok = await _c.connect(cloud);
    if (!mounted) return;
    setState(() {
      _connecting = false;
      // CONN-03: cancelado ou falhou, continua como estava.
      _connectFailed = !ok;
    });
  }

  Future<void> _syncNow() async {
    setState(() => _done = false);
    await _c.request();
    if (!mounted) return;
    // SYNC-03: "Sincronizado." ao terminar sem erro.
    setState(() => _done = _c.lastError == null && _c.connected);
  }

  Future<void> _disconnect() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.syncDisconnectTitle),
        content: Text(l.syncDisconnectBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l.syncDisconnect)),
        ],
      ),
    );
    if (confirmed != true) return;
    await _c.disconnect();
    if (mounted) setState(() => _done = false);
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
        final children = <Widget>[
          ListTile(title: Text(l.syncTitle, style: Theme.of(context).textTheme.titleSmall)),
        ];
        Widget connectButton(String cloud) => ListTile(
              key: ValueKey('sync-connect-$cloud'),
              leading: const Icon(Icons.cloud_outlined),
              title: Text(l.syncConnectGoogle),
              enabled: !_connecting,
              onTap: () => _connect(cloud),
            );
        if (_connecting) {
          children.add(ListTile(
            leading: const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
            title: Text(l.syncConnecting),
            trailing: widget.cancelConnect == null
                ? null
                : TextButton(onPressed: widget.cancelConnect, child: Text(l.cancel)),
          ));
        } else if (!_c.connected) {
          // CONN-07: só as nuvens disponíveis; sem os IDs, nenhuma.
          if (widget.clouds.isEmpty) children.add(ListTile(title: Text(l.syncUnavailable)));
          children.addAll(widget.clouds.map(connectButton));
        } else {
          final account = _c.account;
          if (account != null) children.add(ListTile(title: Text(l.syncConnectedAs(account))));
          if (_c.status == SyncStatus.needsLogin) {
            // CONN-06: não sincroniza até um novo login.
            children.add(ListTile(title: Text(l.syncNeedsLogin)));
            final cloud = _c.cloud;
            if (cloud != null) children.add(connectButton(cloud));
          } else {
            final running = _c.status == SyncStatus.running;
            children.add(ListTile(
              key: const ValueKey('sync-now'),
              leading: const Icon(Icons.sync),
              title: Text(l.syncNow),
              trailing: running ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)) : null,
              onTap: _syncNow,
            ));
            if (running) children.add(ListTile(title: Text(l.syncRunning)));
            if (_done && !running) children.add(ListTile(title: Text(l.syncDone)));
          }
          final last = _c.lastSyncAt;
          if (last != null) children.add(ListTile(title: Text(l.syncLast(when(last)))));
          final error = _c.lastError;
          if (error != null && _c.status != SyncStatus.needsLogin) {
            children.add(ListTile(title: Text(syncErrorMessage(l, error))));
          }
          final backup = _c.lastBackupAt;
          if (backup != null) children.add(ListTile(title: Text(l.syncBackupSaved(when(backup)))));
          children.add(ListTile(
            key: const ValueKey('sync-disconnect'),
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(l.syncDisconnect),
            onTap: _disconnect,
          ));
        }
        if (_connectFailed && !_connecting) children.add(ListTile(title: Text(l.syncConnectFailed)));
        return Column(children: children);
      },
    );
  }
}
