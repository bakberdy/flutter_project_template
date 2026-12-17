import 'package:client_auth/src/features/registration/data/api/registration_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated registration client on the public (guest-callable) API
/// client: `users_register_user` is authenticated by the registration
/// token in its body.
@module
abstract class RegistrationApiModule {
  @lazySingleton
  RegistrationApi registrationApi(
    @Named('publicApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(RegistrationApi.new);
}
