import 'dart:async';

import 'package:client_profile/src/features/public_profile/domain/analytics/get_public_profile_events.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/repositories/public_profile_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetPublicProfileParams extends Equatable {
  const GetPublicProfileParams(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

/// Loads another person's public profile (BRQ-02 S1, S2, A1, A2, A13, AC1,
/// AC2). A failed load is tracked once, without the user id or any profile
/// value.
@lazySingleton
class GetPublicProfileUseCase
    extends UseCase<PublicProfile, GetPublicProfileParams> {
  GetPublicProfileUseCase(this._repository);

  final PublicProfileRepository _repository;

  @override
  FutureEither<PublicProfile> call(GetPublicProfileParams params) async {
    final result = await _repository.getPublicProfile(params.userId);
    result.fold(
      (failure) => unawaited(
        Analytics.track(GetPublicProfileUseCaseEvent.failure(failure)),
      ),
      (_) {},
    );
    return result;
  }
}
