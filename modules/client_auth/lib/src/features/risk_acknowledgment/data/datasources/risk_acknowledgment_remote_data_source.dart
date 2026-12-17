import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart';
import 'package:injectable/injectable.dart';

/// `users_get_current_user` and `users_accept_risk_acknowledgment` of the
/// generated `/v1` client.
abstract interface class RiskAcknowledgmentRemoteDataSource {
  Future<UserAccountResponse> getCurrentUser();

  Future<UserAcknowledgmentResponse> accept(UserAcknowledgmentRequest body);
}

@Singleton(as: RiskAcknowledgmentRemoteDataSource)
class RiskAcknowledgmentRemoteDataSourceImpl
    implements RiskAcknowledgmentRemoteDataSource {
  RiskAcknowledgmentRemoteDataSourceImpl(this._api);

  final RiskAcknowledgmentApi _api;

  @override
  Future<UserAccountResponse> getCurrentUser() =>
      _api.users.usersGetCurrentUser();

  @override
  Future<UserAcknowledgmentResponse> accept(UserAcknowledgmentRequest body) =>
      _api.users.usersAcceptRiskAcknowledgment(body: body);
}
