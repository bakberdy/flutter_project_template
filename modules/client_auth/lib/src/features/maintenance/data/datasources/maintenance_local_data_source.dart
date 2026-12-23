import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The dismissed maintenance window in the [LocalStorage] of the device.
abstract interface class MaintenanceLocalDataSource {
  Future<String?> readDismissedWindow();

  Future<void> writeDismissedWindow(String windowKey);
}

@Singleton(as: MaintenanceLocalDataSource)
class MaintenanceLocalDataSourceImpl implements MaintenanceLocalDataSource {
  const MaintenanceLocalDataSourceImpl(this._storage);

  static const key = 'dismissed_maintenance_window';

  final LocalStorage _storage;

  @override
  Future<String?> readDismissedWindow() => _storage.read(key: key);

  @override
  Future<void> writeDismissedWindow(String windowKey) =>
      _storage.write(key: key, value: windowKey);
}
