import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_editor/data/mappers/profile_editor_failure_mapper.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: ProfileEditorRepository)
class ProfileEditorRepositoryImpl implements ProfileEditorRepository {
  ProfileEditorRepositoryImpl(this._remoteDataSource);

  final ProfileEditorRemoteDataSource _remoteDataSource;

  @override
  FutureEither<EditableProfile> load() => _run(
    'load',
    _remoteDataSource.getOwnProfile,
  );

  @override
  FutureEither<EditableProfile> save(EditableProfile profile) => _run(
    'save',
    () => _remoteDataSource.updateDisplayName(profile.displayName.trim()),
  );

  FutureEither<EditableProfile> _run(
    String operation,
    Future<EditableProfile> Function() body,
  ) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        return Left(failure.toProfileEditorFailure());
      }
      // An answer the data source could not read is an error, not an
      // exception.
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
