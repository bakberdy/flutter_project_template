import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/models/app_config_model.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AppConfigRepository)
class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl(this._remoteDataSource);

  final AppConfigRemoteDataSource _remoteDataSource;

  @override
  FutureEither<AppVersionGate?> versionGate() async {
    try {
      final gate = (await _remoteDataSource.getConfig()).versionGate;
      return Right(
        gate == null
            ? null
            : AppVersionGate(
                kind: switch (gate.update) {
                  UpdatePolicy.none => AppUpdateKind.none,
                  UpdatePolicy.optional => AppUpdateKind.optional,
                  UpdatePolicy.required => AppUpdateKind.mandatory,
                },
                latestVersion: gate.latestVersion,
                storeUrl: gate.storeUrl,
              ),
      );
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.versionGate'));
      }
      // A response that cannot be read throws an error, not an exception.
      return Left(InvalidResponseFailure(source: '$runtimeType.versionGate'));
    }
  }
}
