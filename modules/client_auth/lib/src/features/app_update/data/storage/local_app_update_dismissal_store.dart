import 'package:client_auth/src/features/app_update/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Keeps the dismissed `latest_version` in the [LocalStorage] of the device
/// (Story 101.8, D3). The version is also held in memory, so a write that
/// fails does not bring the banner back during the same run.
@Singleton(as: AppUpdateDismissalStore)
class LocalAppUpdateDismissalStore implements AppUpdateDismissalStore {
  LocalAppUpdateDismissalStore(this._storage);

  static const key = 'dismissed_app_update_version';

  final LocalStorage _storage;
  String? _dismissed;

  @override
  FutureEither<String?> read() async {
    try {
      return Right(_dismissed ?? await _storage.read(key: key));
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.read'));
    }
  }

  @override
  FutureEither<Unit> write(String latestVersion) async {
    _dismissed = latestVersion;
    try {
      await _storage.write(key: key, value: latestVersion);
      return const Right(unit);
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.write'));
    }
  }
}
