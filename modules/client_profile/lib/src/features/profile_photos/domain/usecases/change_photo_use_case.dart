import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/photo_selection_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ChangePhotoParams extends Equatable {
  const ChangePhotoParams({
    required this.source,
    required this.editorTitle,
    required this.onProgress,
  });

  /// Where the photo comes from.
  final PhotoSource source;

  /// Title of the system crop editor.
  final String editorTitle;

  /// Share (0..1) of the bytes sent.
  final void Function(double progress) onProgress;

  @override
  List<Object?> get props => [source, editorTitle];
}

/// Changes the avatar: the user picks and crops a photo, the file is checked
/// (JPEG, PNG or HEIC, at most 10 MB), uploaded and attached. Nothing is
/// attached unless every step succeeds, so the previous photo stays. A changed
/// photo tells [OwnProfileChanges], so the own profile reloads. A failure is
/// tracked once, without any file value. The [PhotoOutcome] says what to
/// show: a cancelled picker is unchanged, and denied access to the library or
/// the camera is its own outcome; any other failure is returned.
@lazySingleton
class ChangePhotoUseCase extends UseCase<PhotoOutcome, ChangePhotoParams> {
  ChangePhotoUseCase(this._selector, this._repository, this._changes);

  /// The largest photo a service is expected to take.
  static const maxBytes = 10 * 1024 * 1024;

  static const _allowedTypes = {'image/jpeg', 'image/png', 'image/heic'};

  final PhotoSelectionRepository _selector;
  final ProfilePhotosRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<PhotoOutcome> call(ChangePhotoParams params) async {
    final selected = await _selector.select(
      source: params.source,
      editorTitle: params.editorTitle,
    );
    return selected.fold<FutureEither<PhotoOutcome>>(
      (failure) async => _failed(failure),
      (file) async {
        if (file == null) return const Right(PhotoOutcome.unchanged());
        final invalid = _check(file);
        if (invalid != null) return _failed(invalid);
        final uploaded = await _repository.upload(
          file: file,
          onProgress: params.onProgress,
        );
        return uploaded.fold(_failed, (_) {
          _changes.notify();
          return const Right(PhotoOutcome.updated());
        });
      },
    );
  }

  Failure? _check(AppPickedFile file) {
    if (file.bytes.length > maxBytes) {
      return PhotoTooLargeFailure(source: '$runtimeType');
    }
    if (!_allowedTypes.contains(file.contentType)) {
      return PhotoUnsupportedFormatFailure(source: '$runtimeType');
    }
    return null;
  }

  Either<Failure, PhotoOutcome> _failed(Failure failure) {
    unawaited(
      Analytics.track(ProfilePhotosUseCaseEvent.failure('change', failure)),
    );
    if (failure is PhotoAccessDeniedFailure) {
      return const Right(PhotoOutcome.accessDenied());
    }
    return Left(failure);
  }
}
