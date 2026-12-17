import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ChangePhotoParams extends Equatable {
  const ChangePhotoParams({
    required this.kind,
    required this.editorTitle,
    required this.onProgress,
  });

  final PhotoKind kind;

  /// Title of the system crop editor.
  final String editorTitle;

  /// Share (0..1) of the bytes sent.
  final void Function(double progress) onProgress;

  @override
  List<Object?> get props => [kind, editorTitle];
}

/// What happened to a [ChangePhotoUseCase] run that did not fail.
enum PhotoChangeOutcome { changed, cancelled }

/// Changes the avatar or the cover (BRQ-02 S9 steps 2–3, R12, A14, A19):
/// the user picks and crops a photo, the file is checked (JPEG, PNG or HEIC,
/// at most 10 MB), uploaded and attached. Nothing is attached unless every
/// step succeeds, so the previous photo stays. A changed photo tells
/// [OwnProfileChanges], so the own profile reloads. A failure is tracked
/// once, without any file value.
@lazySingleton
class ChangePhotoUseCase
    extends UseCase<PhotoChangeOutcome, ChangePhotoParams> {
  ChangePhotoUseCase(this._selector, this._repository, this._changes);

  /// The largest photo the backend takes (BRQ-02 R12).
  static const maxBytes = 10 * 1024 * 1024;

  static const _allowedTypes = {'image/jpeg', 'image/png', 'image/heic'};

  final PhotoSelector _selector;
  final ProfilePhotosRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<PhotoChangeOutcome> call(ChangePhotoParams params) async {
    final selected = await _selector.select(
      params.kind,
      editorTitle: params.editorTitle,
    );
    return selected.fold<FutureEither<PhotoChangeOutcome>>(
      (failure) async => _failed(failure),
      (file) async {
        if (file == null) return const Right(PhotoChangeOutcome.cancelled);
        final invalid = _check(file);
        if (invalid != null) return _failed(invalid);
        final uploaded = await _repository.upload(
          kind: params.kind,
          file: file,
          onProgress: params.onProgress,
        );
        return uploaded.fold(_failed, (_) {
          _changes.notify();
          return const Right(PhotoChangeOutcome.changed);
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

  Either<Failure, PhotoChangeOutcome> _failed(Failure failure) {
    unawaited(
      Analytics.track(ProfilePhotosUseCaseEvent.failure('change', failure)),
    );
    return Left(failure);
  }
}
