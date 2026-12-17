import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Undo" after a removal: the previous photo returns while its media
/// object still exists. Tells [OwnProfileChanges].
@lazySingleton
class RestorePhotoUseCase extends UseCase<Unit, String> {
  RestorePhotoUseCase(this._repository, this._changes);

  final ProfilePhotosRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<Unit> call(String params) async {
    final result = await _repository.restore(params);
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
