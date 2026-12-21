import 'package:client_profile/src/common/domain/repositories/data_export_id_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Keeps the export id of this device in the [LocalStorage].
@Singleton(as: DataExportIdRepository)
class LocalDataExportIdRepository implements DataExportIdRepository {
  LocalDataExportIdRepository(this._storage);

  static const key = 'data_export_id';

  final LocalStorage _storage;

  @override
  FutureEither<String?> read() => _guard('read', () => _storage.read(key: key));

  @override
  FutureEither<Unit> write(String exportId) => _guard('write', () async {
    await _storage.write(key: key, value: exportId);
    return unit;
  });

  @override
  FutureEither<Unit> clear() => _guard('clear', () async {
    await _storage.delete(key: key);
    return unit;
  });

  FutureEither<T> _guard<T>(
    String operation,
    Future<T> Function() body,
  ) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
