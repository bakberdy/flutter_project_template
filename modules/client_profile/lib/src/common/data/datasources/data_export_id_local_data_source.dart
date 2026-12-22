import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Remembers the export of this device between app runs, in the
/// [LocalStorage]. A storage error is thrown, and the repository maps it.
abstract interface class DataExportIdLocalDataSource {
  Future<String?> read();

  Future<void> write(String exportId);

  Future<void> clear();
}

@LazySingleton(as: DataExportIdLocalDataSource)
class DataExportIdLocalDataSourceImpl implements DataExportIdLocalDataSource {
  DataExportIdLocalDataSourceImpl(this._storage);

  static const key = 'data_export_id';

  final LocalStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String exportId) =>
      _storage.write(key: key, value: exportId);

  @override
  Future<void> clear() => _storage.delete(key: key);
}
