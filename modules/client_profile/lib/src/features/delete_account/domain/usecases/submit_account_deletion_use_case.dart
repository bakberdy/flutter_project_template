import 'dart:async';

import 'package:client_profile/src/common/domain/local_account_data.dart';
import 'package:client_profile/src/features/delete_account/domain/analytics/account_deletion_events.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Requests the deletion of the account. Once it is accepted the account has
/// no valid session, so the hooks of the other modules run and everything the
/// device kept of the account is cleared: nothing of it stays behind. A
/// failure is tracked once.
@lazySingleton
class SubmitAccountDeletionUseCase
    extends UseCase<DeletionRequested, DeletionReason> {
  SubmitAccountDeletionUseCase(
    this._repository,
    this._localData,
    this._hooks,
  );

  final AccountDeletionRepository _repository;
  final LocalAccountData _localData;
  final SignOutHooks _hooks;

  @override
  FutureEither<DeletionRequested> call(DeletionReason params) async {
    final result = await _repository.request(params);
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) {
      unawaited(
        Analytics.track(
          AccountDeletionUseCaseEvent.failure('request', failure),
        ),
      );
      return result;
    }
    await _hooks.run();
    // The deletion is done; a device that cannot clear itself must not turn
    // that into a failed deletion.
    await _localData.clear();
    return result;
  }
}
