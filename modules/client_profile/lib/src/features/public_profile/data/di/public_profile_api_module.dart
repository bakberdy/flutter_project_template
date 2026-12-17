import 'package:client_profile/src/features/public_profile/data/api/public_profile_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated public-profile client on the signed-in API client:
/// `users_get_public_profile` needs the bearer token.
@module
abstract class PublicProfileApiModule {
  @lazySingleton
  PublicProfileApi publicProfileApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(PublicProfileApi.new);
}
