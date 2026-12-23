import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The dismissed `latest_version` in the [LocalStorage] of the device.
abstract interface class AppUpdateLocalDataSource {
  Future<String?> readDismissedVersion();

  Future<void> writeDismissedVersion(String latestVersion);
}

@Singleton(as: AppUpdateLocalDataSource)
class AppUpdateLocalDataSourceImpl implements AppUpdateLocalDataSource {
  const AppUpdateLocalDataSourceImpl(this._storage);

  static const key = 'dismissed_app_update_version';

  final LocalStorage _storage;

  @override
  Future<String?> readDismissedVersion() => _storage.read(key: key);

  @override
  Future<void> writeDismissedVersion(String latestVersion) =>
      _storage.write(key: key, value: latestVersion);
}
