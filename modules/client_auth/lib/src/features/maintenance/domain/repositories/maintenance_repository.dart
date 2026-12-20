import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_window.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Reads the maintenance window of the app config
/// (`app_configs_get_config`).
abstract interface class MaintenanceRepository {
  /// The window; null when the server sent none. [force] skips the cache.
  FutureEither<MaintenanceWindow?> window({bool force = false});
}

/// The banner the user dismissed, by [MaintenanceWindow.key].
abstract interface class MaintenanceDismissalStore {
  FutureEither<String?> read();

  FutureEither<Unit> write(String key);
}
