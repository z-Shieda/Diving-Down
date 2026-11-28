import '../domain/sync/manual_sync.dart';
import 'app_localizations.dart';

/// Texto de cada erro ao ler o arquivo de sincronização (ERR-03, ERR-04, ERR-10).
String syncErrorMessage(AppLocalizations l, SyncError error) => switch (error) {
      SyncError.damaged => l.syncErrorDamaged,
      SyncError.newerVersion => l.syncErrorNewerVersion,
    };
