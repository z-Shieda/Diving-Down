import 'package:flutter/widgets.dart';

import '../domain/sync/sync_controller.dart';

/// Entrega o [SyncController] às telas de dados, para recarregarem quando a sincronização
/// muda o banco (SYNC-05).
class DataRevisionScope extends InheritedWidget {
  const DataRevisionScope({super.key, required this.sync, required super.child});

  final SyncController sync;

  static SyncController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DataRevisionScope>()?.sync;

  @override
  bool updateShouldNotify(DataRevisionScope oldWidget) => sync != oldWidget.sync;
}

/// Tela que chama o próprio [reloadData] quando `dataRevision` sobe (SYNC-05).
mixin ReloadOnSync<T extends StatefulWidget> on State<T> {
  SyncController? _sync;
  var _revision = 0;

  /// O `load()` que a tela já tem.
  void reloadData();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sync = DataRevisionScope.of(context);
    if (sync == _sync) return;
    _sync?.removeListener(_check);
    _sync = sync?..addListener(_check);
    _revision = sync?.dataRevision ?? 0;
  }

  void _check() {
    final revision = _sync!.dataRevision;
    if (revision == _revision) return;
    _revision = revision;
    if (mounted) reloadData();
  }

  @override
  void dispose() {
    _sync?.removeListener(_check);
    super.dispose();
  }
}
