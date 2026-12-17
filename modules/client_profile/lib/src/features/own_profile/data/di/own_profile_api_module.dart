import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated own-profile client on the signed-in API client:
/// `users_get_own_profile` needs the bearer token.
@module
abstract class OwnProfileApiModule {
  @lazySingleton
  OwnProfileApi ownProfileApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(OwnProfileApi.new);
}
