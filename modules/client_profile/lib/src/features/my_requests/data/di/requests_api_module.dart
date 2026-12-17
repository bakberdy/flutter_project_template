import 'package:client_profile/src/features/my_requests/data/api/requests_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated requests client on the signed-in API client.
@module
abstract class RequestsApiModule {
  @lazySingleton
  RequestsApi requestsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(RequestsApi.new);
}
