import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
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
    required PhotoKind kind,
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  }) => _run('upload', () async {
    final contentType = file.contentType;
    if (contentType == null) {
      throw const FormatException('No content type');
    }
    final reserved = await _remoteDataSource.createUpload(
      kind: kind,
      contentType: contentType,
      sizeBytes: file.bytes.length,
    );
    await _remoteDataSource.putBytes(
      url: reserved.uploadUrl,
      headers: reserved.uploadHeaders,
      bytes: file.bytes,
      onProgress: onProgress,
    );
    await _remoteDataSource.completeUpload(reserved.mediaId);
    await _remoteDataSource.attach(kind, reserved.mediaId);
  });

  @override
  FutureEither<Unit> remove(PhotoKind kind) =>
      _run('remove', () => _remoteDataSource.detach(kind));

  @override
  FutureEither<Unit> restore(PhotoKind kind, String mediaId) =>
      _run('restore', () => _remoteDataSource.attach(kind, mediaId));

  @override
  FutureEither<Unit> describe({
    required String mediaId,
    required String? description,
  }) => _run(
    'describe',
    () => _remoteDataSource.setAltText(mediaId, description),
  );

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
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }

  /// The upload reasons by `details.error_code`, never by message text.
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
