import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class RestorePhotoParams extends Equatable {
  const RestorePhotoParams({required this.kind, required this.mediaId});

  final PhotoKind kind;
  final String mediaId;

  @override
  List<Object?> get props => [kind, mediaId];
}

/// "Undo" after a removal (BRQ-02 A21): the previous photo returns while its
/// media object still exists. Tells [OwnProfileChanges].
@lazySingleton
class RestorePhotoUseCase extends UseCase<Unit, RestorePhotoParams> {
  RestorePhotoUseCase(this._repository, this._changes);

  final ProfilePhotosRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<Unit> call(RestorePhotoParams params) async {
    final result = await _repository.restore(params.kind, params.mediaId);
    return result.fold<Either<Failure, Unit>>(
      (failure) {
        unawaited(
          Analytics.track(
            ProfilePhotosUseCaseEvent.failure('restore', failure),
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
