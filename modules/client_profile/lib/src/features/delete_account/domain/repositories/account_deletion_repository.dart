import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:core/core.dart';

/// Deleting the account: its consequences and the request.
abstract interface class AccountDeletionRepository {
  FutureEither<DeletionPreview> preview();

  /// Requests the deletion; every session is ended at once.
  FutureEither<DeletionRequested> request(DeletionReason reason);
}
