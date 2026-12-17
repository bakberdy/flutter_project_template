import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated settings client on the signed-in API client.
@module
abstract class SettingsApiModule {
  @lazySingleton
  SettingsApi settingsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(SettingsApi.new);
}
