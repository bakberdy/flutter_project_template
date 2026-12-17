import 'dart:async';

import 'package:client_profile/src/features/delete_account/domain/analytics/account_deletion_events.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Requests the deletion of the account (BRQ-02 S5 step 2, R7, AC8, A7).
/// The server revokes every session at once and returns the latest date of
/// erasure. A failure is tracked once.
@lazySingleton
class SubmitAccountDeletionUseCase
    extends UseCase<DeletionRequested, DeletionReason> {
  SubmitAccountDeletionUseCase(this._repository);

  final AccountDeletionRepository _repository;

  @override
  FutureEither<DeletionRequested> call(DeletionReason params) async {
    final result = await _repository.request(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          AccountDeletionUseCaseEvent.failure('request', failure),
        ),
      ),
      (_) {},
    );
    return result;
  }
}
