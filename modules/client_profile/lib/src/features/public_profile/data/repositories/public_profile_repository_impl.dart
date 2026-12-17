import 'package:client_profile/src/features/public_profile/data/datasources/public_profile_remote_data_source.dart';
import 'package:client_profile/src/features/public_profile/data/mappers/public_profile_failure_mapper.dart';
import 'package:client_profile/src/features/public_profile/data/mappers/public_profile_mapper.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/repositories/public_profile_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PublicProfileRepository)
class PublicProfileRepositoryImpl implements PublicProfileRepository {
  PublicProfileRepositoryImpl(this._remoteDataSource);

  final PublicProfileRemoteDataSource _remoteDataSource;

  @override
  FutureEither<PublicProfile> getPublicProfile(String userId) async {
    try {
      return Right(
        (await _remoteDataSource.getPublicProfile(userId)).toEntity(),
      );
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.getPublicProfile',
        );
        return Left(failure.toPublicProfileFailure());
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(
        InvalidResponseFailure(source: '$runtimeType.getPublicProfile'),
      );
    }
  }
}
