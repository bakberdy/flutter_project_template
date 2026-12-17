import 'dart:async';

import 'package:client_profile/src/features/delete_account/domain/analytics/account_deletion_events.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the consequences of deleting the account (BRQ-02 S5 step 1). A
/// failed load is tracked once.
@lazySingleton
class LoadDeletionPreviewUseCase extends UseCase<DeletionPreview, NoParams> {
  LoadDeletionPreviewUseCase(this._repository);

  final AccountDeletionRepository _repository;

  @override
  FutureEither<DeletionPreview> call(NoParams params) async {
    final result = await _repository.preview();
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          AccountDeletionUseCaseEvent.failure('preview', failure),
        ),
      ),
      (_) {},
    );
    return result;
  }
}
