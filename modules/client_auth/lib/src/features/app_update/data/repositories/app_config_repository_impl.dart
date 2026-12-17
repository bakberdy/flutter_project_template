import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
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
                // Never block on a value this client does not know.
                kind: switch (gate.update) {
                  'optional' => AppUpdateKind.optional,
                  'mandatory' => AppUpdateKind.mandatory,
                  _ => AppUpdateKind.none,
                },
                latestVersion: gate.latestVersion,
                storeUrl: gate.storeUrl,
              ),
      );
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.versionGate'));
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.versionGate'));
    }
  }
}
