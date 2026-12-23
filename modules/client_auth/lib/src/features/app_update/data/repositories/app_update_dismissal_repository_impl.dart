import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_update_local_data_source.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AppUpdateDismissalRepository)
class AppUpdateDismissalRepositoryImpl implements AppUpdateDismissalRepository {
  const AppUpdateDismissalRepositoryImpl(this._local);

  final AppUpdateLocalDataSource _local;

  @override
  FutureEither<String?> read() async {
    try {
      return Right(await _local.readDismissedVersion());
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.read'));
    }
  }

  @override
  FutureEither<Unit> write(String latestVersion) async {
    try {
      await _local.writeDismissedVersion(latestVersion);
      return const Right(unit);
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.write'));
    }
  }
}
