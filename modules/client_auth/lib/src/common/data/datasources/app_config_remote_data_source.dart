import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';

/// Where the app learns whether it must be updated and whether maintenance
/// is planned.
///
/// A real implementation asks the server's app configuration. It needs no
/// signed-in session: the configuration is read before anyone signs in. It
/// keeps no answer: the Bloc that needs one again holds it. [getConfig] with
/// `force` asks for a fresh answer, past any HTTP cache on the way.
///
/// A failed request throws an `Exception` (an `ApiException` or a
/// `DioException` for a transport or HTTP failure); the repositories turn it
/// into a typed failure. A response that cannot be read throws a
/// `FormatException`.
abstract interface class AppConfigRemoteDataSource {
  Future<AppConfigModel> getConfig({bool force = false});
}
