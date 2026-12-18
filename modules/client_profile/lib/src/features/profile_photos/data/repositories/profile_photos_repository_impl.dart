import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: ProfilePhotosRepository)
class ProfilePhotosRepositoryImpl implements ProfilePhotosRepository {
  ProfilePhotosRepositoryImpl(this._remoteDataSource);

  final ProfilePhotosRemoteDataSource _remoteDataSource;

  @override
  FutureEither<Unit> upload({
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  }) => _run(
    'upload',
    () => _remoteDataSource.uploadAvatar(file: file, onProgress: onProgress),
  );

  @override
  FutureEither<Unit> remove() => _run('remove', _remoteDataSource.removeAvatar);

  FutureEither<Unit> _run(
    String operation,
    Future<void> Function() body,
  ) async {
    try {
      await body();
      return const Right(unit);
    } on Object catch (error) {
      if (error is Exception && error is! FormatException) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        return Left(_typed(failure));
      }
      // An answer the data source could not read is an error, not an
      // exception.
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }

  /// The upload reasons by the error code, never by message text.
  Failure _typed(Failure failure) {
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'MEDIA_TOO_LARGE' => PhotoTooLargeFailure(
        source: failure.source,
        details: details,
      ),
      'MEDIA_UNSUPPORTED_FORMAT' ||
      'MEDIA_UNREADABLE' => PhotoUnsupportedFormatFailure(
        source: failure.source,
        details: details,
      ),
      _ => failure,
    };
  }
}
