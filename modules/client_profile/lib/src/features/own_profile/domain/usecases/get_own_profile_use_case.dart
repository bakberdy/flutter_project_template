import 'dart:async';

import 'package:client_profile/src/features/own_profile/domain/analytics/get_own_profile_events.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the signed-in user's own profile (BRQ-02 S1, S2, S3, S7, AC1, AC3).
/// A failed
/// load is tracked once, without any profile value.
@lazySingleton
class GetOwnProfileUseCase extends UseCase<OwnProfile, NoParams> {
  GetOwnProfileUseCase(this._repository);

  final OwnProfileRepository _repository;

  @override
  FutureEither<OwnProfile> call(NoParams params) async {
    final result = await _repository.getOwnProfile();
    result.fold(
      (failure) => unawaited(
        Analytics.track(GetOwnProfileUseCaseEvent.failure(failure)),
      ),
      (_) {},
    );
    return result;
  }
}
