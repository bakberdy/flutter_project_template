import 'package:client_profile/src/features/delete_account/data/api/account_deletion_api.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:injectable/injectable.dart';

/// The preview and request operations of the generated `/v1` client.
abstract interface class AccountDeletionRemoteDataSource {
  Future<UserDeletionPreviewResponse> preview();

  Future<UserDeletionResponse> request(DeletionReason reason);
}

@Singleton(as: AccountDeletionRemoteDataSource)
class AccountDeletionRemoteDataSourceImpl
    implements AccountDeletionRemoteDataSource {
  AccountDeletionRemoteDataSourceImpl(this._api);

  final AccountDeletionApi _api;

  @override
  Future<UserDeletionPreviewResponse> preview() =>
      _api.users.usersPreviewAccountDeletion();

  @override
  Future<UserDeletionResponse> request(DeletionReason reason) =>
      _api.users.usersRequestAccountDeletion(
        body: UserDeletionRequest(
          confirmed: UserDeletionRequestConfirmed.true2,
          reason: switch (reason) {
            DeletionReason.userRequest => UserDeletionRequestReason.userRequest,
            DeletionReason.consentWithdrawn =>
              UserDeletionRequestReason.consentWithdrawn,
          },
        ),
      );
}
