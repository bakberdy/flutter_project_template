import 'dart:async';

import 'package:client_profile/src/common/data/datasources/profile_photo_local_data_source.dart';
import 'package:client_profile/src/common/domain/repositories/profile_photo_cache_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Photo files are only deleted, never read: when the container builds the
/// repository and at every [clear].
@Singleton(as: ProfilePhotoCacheRepository)
class ProfilePhotoCacheRepositoryImpl implements ProfilePhotoCacheRepository {
  ProfilePhotoCacheRepositoryImpl(this._photos);

  @FactoryMethod(preResolve: true)
  static Future<ProfilePhotoCacheRepositoryImpl> create(
    ProfilePhotoLocalDataSource photos,
  ) async {
    final repository = ProfilePhotoCacheRepositoryImpl(photos);
    // A file that cannot be deleted now is tried again at the next start.
    await repository._guard('create', photos.deleteFiles);
    return repository;
  }

  final ProfilePhotoLocalDataSource _photos;

  @override
  FutureEither<Unit> clear() async {
    final memory = await _guard('clear', _photos.clearMemory);
    final files = await _guard('clear', _photos.deleteFiles);
    return memory.flatMap((_) => files);
  }

  FutureEither<Unit> _guard(
    String operation,
    FutureOr<void> Function() body,
  ) async {
    try {
      await body();
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
