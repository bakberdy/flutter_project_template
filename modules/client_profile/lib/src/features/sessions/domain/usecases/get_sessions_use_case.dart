import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/analytics/sessions_events.dart';
import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Lists where the user is signed in, the most recently active
/// first. A failure is tracked once.
@lazySingleton
class GetSessionsUseCase extends UseCase<SessionList, NoParams> {
  GetSessionsUseCase(this._repository);

  final SessionsRepository _repository;

  @override
  FutureEither<SessionList> call(NoParams params) async {
    final result = await _repository.list();
    result.fold(
      (failure) => unawaited(
        Analytics.track(SessionsUseCaseEvent.failure('list', failure)),
      ),
      (_) {},
    );
    return result.map(SessionList.new);
  }
}
