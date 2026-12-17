import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_profile/src/features/own_profile/data/mappers/own_profile_mapper.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: OwnProfileRepository)
class OwnProfileRepositoryImpl implements OwnProfileRepository {
  OwnProfileRepositoryImpl(this._remoteDataSource);

  final OwnProfileRemoteDataSource _remoteDataSource;

  @override
  FutureEither<OwnProfile> getOwnProfile() async {
    try {
      return Right((await _remoteDataSource.getOwnProfile()).toEntity());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(
          await error.toFailure(source: '$runtimeType.getOwnProfile'),
        );
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(
        InvalidResponseFailure(source: '$runtimeType.getOwnProfile'),
      );
    }
  }
}
