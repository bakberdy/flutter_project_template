import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: MaintenanceRepository)
class MaintenanceRepositoryImpl implements MaintenanceRepository {
  MaintenanceRepositoryImpl(this._remoteDataSource);

  final AppConfigRemoteDataSource _remoteDataSource;

  @override
  FutureEither<MaintenanceWindow?> window({bool force = false}) async {
    try {
      final maintenance = (await _remoteDataSource.getConfig(force: force))
          .maintenance;
      if (maintenance == null) return const Right(null);
      final startsAt = maintenance.startsAt;
      final endsAt = maintenance.endsAt;
      // An empty window is no window.
      if (!endsAt.isAfter(startsAt)) return const Right(null);
      return Right(
        MaintenanceWindow(startsAt: startsAt.toUtc(), endsAt: endsAt.toUtc()),
      );
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.window'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.window'));
    }
  }
}
