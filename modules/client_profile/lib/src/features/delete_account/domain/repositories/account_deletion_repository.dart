import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:core/core.dart';

/// `users_preview_account_deletion` and `users_request_account_deletion`.
abstract interface class AccountDeletionRepository {
  FutureEither<DeletionPreview> preview();

  /// Requests the deletion; every session is revoked at once on the server.
  FutureEither<DeletionRequested> request(DeletionReason reason);
}
