import 'dart:async';

import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Removes the avatar without confirmation. A failure is tracked once.
@lazySingleton
class RemovePhotoUseCase extends UseCase<Unit, NoParams> {
  RemovePhotoUseCase(this._repository);

  final ProfilePhotosRepository _repository;

  @override
  FutureEither<Unit> call(NoParams params) async {
    final result = await _repository.remove();
    return result.fold<Either<Failure, Unit>>(
      (failure) {
        unawaited(
          Analytics.track(
            ProfilePhotosUseCaseEvent.failure('remove', failure),
          ),
        );
        return Left(failure);
      },
      (_) => const Right(unit),
    );
  }
}
