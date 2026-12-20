import 'package:client_profile/src/features/delete_account/data/models/deletion_preview_model/deletion_preview_model.dart';
import 'package:client_profile/src/features/delete_account/data/models/deletion_requested_model/deletion_requested_model.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';

/// Deleting the account.
///
/// Both operations need a signed-in session, which a restricted account has
/// too. A failure is an exception the repository maps with `toFailure`: an
/// `ApiException` for a refused or lost request.
abstract interface class AccountDeletionRemoteDataSource {
  /// What a deletion would do: how long until the data is erased.
  Future<DeletionPreviewModel> preview();

  /// Requests the deletion for [reason]. After it succeeds the account has no
  /// valid session: every device is signed out, and a sign-in is refused until
  /// the data is erased.
  Future<DeletionRequestedModel> request(DeletionReason reason);
}
