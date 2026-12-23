import 'package:client_auth/src/common/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/maintenance/data/datasources/maintenance_local_data_source.dart';
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: MaintenanceDismissalRepository)
class MaintenanceDismissalRepositoryImpl
    implements MaintenanceDismissalRepository {
  const MaintenanceDismissalRepositoryImpl(this._local);

  final MaintenanceLocalDataSource _local;

  @override
  FutureEither<String?> read() async {
    try {
      return Right(await _local.readDismissedWindow());
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.read'));
    }
  }

  @override
  FutureEither<Unit> write(String key) async {
    try {
      await _local.writeDismissedWindow(key);
      return const Right(unit);
    } on Object {
      return Left(AppUpdateStorageFailure(source: '$runtimeType.write'));
    }
  }
}
