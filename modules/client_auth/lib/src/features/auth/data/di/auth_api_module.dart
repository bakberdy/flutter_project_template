import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated `auth` client on the public (guest-callable) API client,
/// and a second one on the signed-in API client for the bearer phone
/// verification (Story 101.4).
@module
abstract class AuthApiModule {
  @lazySingleton
  AuthApi authApi(@Named('publicApiClient') ApiClient apiClient) =>
      apiClient.createGeneratedClient(AuthApi.new);

  @Named('protectedAuthApi')
  @lazySingleton
  AuthApi protectedAuthApiClient(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(AuthApi.new);
}
