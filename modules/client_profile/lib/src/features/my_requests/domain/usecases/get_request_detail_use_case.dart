import 'dart:async';

import 'package:client_profile/src/features/my_requests/domain/analytics/requests_events.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/repositories/requests_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads the requests of the user (BRQ-02 S8). A failure is tracked once,
/// without any request value.
@lazySingleton
class GetRequestDetailUseCase extends UseCase<RequestDetail, String> {
  GetRequestDetailUseCase(this._repository);

  final RequestsRepository _repository;

  @override
  FutureEither<RequestDetail> call(String params) async {
    final result = await _repository.detail(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(RequestsUseCaseEvent.failure('detail', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
