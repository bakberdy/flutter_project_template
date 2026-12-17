import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Removes the avatar or the cover without confirmation (BRQ-02 S9 step 5,
/// A15, A21) and tells [OwnProfileChanges]. A failure is tracked once.
@lazySingleton
class RemovePhotoUseCase extends UseCase<Unit, PhotoKind> {
  RemovePhotoUseCase(this._repository, this._changes);

  final ProfilePhotosRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<Unit> call(PhotoKind params) async {
    final result = await _repository.remove(params);
    return result.fold<Either<Failure, Unit>>(
      (failure) {
        unawaited(
          Analytics.track(
            ProfilePhotosUseCaseEvent.failure('remove', failure),
          ),
        );
        return Left(failure);
      },
      (_) {
        _changes.notify();
        return const Right(unit);
      },
    );
  }
}
