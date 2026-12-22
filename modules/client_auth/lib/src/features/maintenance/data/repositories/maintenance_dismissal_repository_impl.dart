import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Keeps the dismissed window in the [LocalStorage] of the device, and in
/// memory, so a failed write does not bring the banner back during the run.
@Singleton(as: MaintenanceDismissalRepository)
class LocalMaintenanceDismissalRepository
    implements MaintenanceDismissalRepository {
  LocalMaintenanceDismissalRepository(this._storage);

  static const storageKey = 'dismissed_maintenance_window';

  final LocalStorage _storage;
  String? _dismissed;

  @override
  FutureEither<String?> read() async {
    try {
      return Right(_dismissed ?? await _storage.read(key: storageKey));
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.read'));
    }
  }

  @override
  FutureEither<Unit> write(String key) async {
    _dismissed = key;
    try {
      await _storage.write(key: storageKey, value: key);
      return const Right(unit);
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.write'));
    }
  }
}
