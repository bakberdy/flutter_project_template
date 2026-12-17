import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated app config client on the public (guest-callable) API
/// client: `app_configs_get_config` needs no session.
@module
abstract class AppConfigApiModule {
  @lazySingleton
  AppConfigApi appConfigApi(
    @Named('publicApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(AppConfigApi.new);
}
