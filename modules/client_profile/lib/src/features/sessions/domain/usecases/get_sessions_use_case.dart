import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/analytics/sessions_events.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Lists where the user is signed in (BRQ-01 A19), the most recently active
/// first. A failure is tracked once.
@lazySingleton
class GetSessionsUseCase extends UseCase<List<DeviceSession>, NoParams> {
  GetSessionsUseCase(this._repository);

  final SessionsRepository _repository;

  @override
  FutureEither<List<DeviceSession>> call(NoParams params) async {
    final result = await _repository.list();
    result.fold(
      (failure) => unawaited(
        Analytics.track(SessionsUseCaseEvent.failure('list', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
