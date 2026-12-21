import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Remembers the export of this device between app runs, in the
/// [LocalStorage]. A storage error is thrown, and the repository maps it.
@lazySingleton
class DataExportIdLocalDataSource {
  DataExportIdLocalDataSource(this._storage);

  static const key = 'data_export_id';

  final LocalStorage _storage;

  Future<String?> read() => _storage.read(key: key);

  Future<void> write(String exportId) =>
      _storage.write(key: key, value: exportId);

  Future<void> clear() => _storage.delete(key: key);
}
