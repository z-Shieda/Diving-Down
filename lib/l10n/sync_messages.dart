import '../domain/sync/sync_service.dart';
import 'app_localizations.dart';

/// Texto de cada erro da sincronização (ERR-01, ERR-03, ERR-04, ERR-06, ERR-10, CONN-06).
String syncErrorMessage(AppLocalizations l, SyncError error) => switch (error) {
      SyncError.offline => l.syncErrorOffline,
      SyncError.noSpace => l.syncErrorNoSpace,
      SyncError.damaged => l.syncErrorDamaged,
      SyncError.newerVersion => l.syncErrorNewerVersion,
      SyncError.needsLogin => l.syncNeedsLogin,
    };
