import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/analytics/settings_events.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Saves the feed mode, read by the feed (BRQ-02 S4 step 2, FR-031): true is
/// personalized, false the non-personalized feed.
@lazySingleton
class SetFeedPersonalizedUseCase extends UseCase<Unit, bool> {
  SetFeedPersonalizedUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  FutureEither<Unit> call(bool params) async {
    final result = await _repository.setFeedPersonalized(
      personalized: params,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(SettingsUseCaseEvent.failure('feed_mode', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
