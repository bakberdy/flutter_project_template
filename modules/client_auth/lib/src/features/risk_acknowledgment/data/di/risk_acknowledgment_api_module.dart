import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated risk-acknowledgment client on the API client that sends the
/// bearer token: both operations belong to a signed-in user.
@module
abstract class RiskAcknowledgmentApiModule {
  @lazySingleton
  RiskAcknowledgmentApi riskAcknowledgmentApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(RiskAcknowledgmentApi.new);
}
