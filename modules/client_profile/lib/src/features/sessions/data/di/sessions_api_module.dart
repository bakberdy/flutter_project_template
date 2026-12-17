import 'package:client_profile/src/features/sessions/data/api/sessions_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated sessions client on the signed-in API client.
@module
abstract class SessionsApiModule {
  @lazySingleton
  SessionsApi sessionsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(SessionsApi.new);
}
