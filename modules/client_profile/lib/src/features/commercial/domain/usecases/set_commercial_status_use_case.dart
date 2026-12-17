import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/commercial/domain/analytics/commercial_events.dart';
import 'package:client_profile/src/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Turns "I organize commercially" on or off (BRQ-02 S7, R9, AC11): the
/// profile shows "Commercial" and so do all the user's event cards. A badge
/// a moderator set cannot be turned off by the user (the server refuses with
/// `COMMERCIAL_SET_BY_MODERATOR`). A change tells [OwnProfileChanges], so the
/// own profile reloads; a failure is tracked once.
@lazySingleton
class SetCommercialStatusUseCase extends UseCase<Unit, bool> {
  SetCommercialStatusUseCase(this._repository, this._changes);

  final CommercialRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<Unit> call(bool params) async {
    final result = await _repository.set(isCommercial: params);
    return result.fold<Either<Failure, Unit>>(
      (failure) {
        unawaited(
          Analytics.track(SetCommercialUseCaseEvent.failure(failure)),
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
