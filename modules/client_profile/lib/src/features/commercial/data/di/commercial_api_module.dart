import 'package:client_profile/src/features/commercial/data/api/commercial_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated commercial-status client on the signed-in API client.
@module
abstract class CommercialApiModule {
  @lazySingleton
  CommercialApi commercialApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(CommercialApi.new);
}
