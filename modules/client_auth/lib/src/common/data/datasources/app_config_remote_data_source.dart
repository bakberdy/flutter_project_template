import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';

/// Where the app learns whether it must be updated and whether maintenance
/// is planned.
///
/// A real implementation asks the server's app configuration. It needs no
/// signed-in session: the configuration is read before anyone signs in. It
/// may keep an answer for a few minutes and share one running request
/// between callers, so the version gate and the maintenance window cost one
/// request; [getConfig] with `force` skips that cache.
///
/// A failed request throws an `Exception` (an `ApiException` or a
/// `DioException` for a transport or HTTP failure); the repositories turn it
/// into a typed failure. A response that cannot be read throws a
/// `FormatException`.
abstract interface class AppConfigRemoteDataSource {
  Future<AppConfigModel> getConfig({bool force = false});
}
