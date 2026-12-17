import 'package:client_profile/src/features/profile_photos/data/api/profile_photos_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated photos client on the signed-in API client.
@module
abstract class ProfilePhotosApiModule {
  @lazySingleton
  ProfilePhotosApi profilePhotosApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(ProfilePhotosApi.new);
}
