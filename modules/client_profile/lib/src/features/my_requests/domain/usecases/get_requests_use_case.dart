import 'dart:async';

import 'package:client_profile/src/features/my_requests/domain/analytics/requests_events.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:client_profile/src/features/my_requests/domain/repositories/requests_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads the requests of the user (BRQ-02 S8). A failure is tracked once,
/// without any request value.
@lazySingleton
class GetRequestsUseCase
    extends UseCase<List<RequestItem>, RequestGroupFilter> {
  GetRequestsUseCase(this._repository);

  final RequestsRepository _repository;

  @override
  FutureEither<List<RequestItem>> call(RequestGroupFilter params) async {
    final result = await _repository.list(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(RequestsUseCaseEvent.failure('list', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
