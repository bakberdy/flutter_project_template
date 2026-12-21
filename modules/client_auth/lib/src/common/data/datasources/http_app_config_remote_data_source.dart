import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/app_config_model/app_config_model.dart';
import 'package:core/core.dart';

/// THE WORKED EXAMPLE of "Connect your backend": [AppConfigRemoteDataSource]
/// over HTTP, with the client of `core`.
///
/// It asks `GET {path}` and reads this JSON (the example contract: change
/// `AppConfigModel` to the shape of your own server):
///
/// ```json
/// {
///   "version_gate": {
///     "kind": "none | optional | required",
///     "latest_version": "1.4.0",
///     "store_url": "https://example.com/app"
///   },
///   "maintenance": {
///     "starts_at": "2026-01-01T10:00:00Z",
///     "ends_at": "2026-01-01T12:00:00Z"
///   }
/// }
/// ```
///
/// Both blocks are optional. The app registers it through `useHttpAppConfig`
/// (in the app's `lib/di/connect_backend_example.dart`);
/// `docs/connect-your-backend.md` walks through it.
///
/// A failed request throws an [ApiException]; the repositories turn it into a
/// typed failure, with the [ApiErrorInterpreter] the app registered. An
/// answer that cannot be read throws a [FormatException] (an unknown kind,
/// a malformed date) or a [TypeError] (a missing field).
class HttpAppConfigRemoteDataSource implements AppConfigRemoteDataSource {
  HttpAppConfigRemoteDataSource(this._client, {this.path = '/app-config'});

  /// A client that needs no session: the configuration is read before anyone
  /// signs in (the public client of `core`).
  final ApiClient _client;

  /// The path of the configuration on the server.
  final String path;

  @override
  Future<AppConfigModel> getConfig({bool force = false}) async {
    final response = await _client.get<Map<String, dynamic>>(path);
    final body = response.data;
    if (body == null) {
      throw const FormatException('The app configuration has no body.');
    }
    return AppConfigModel.fromJson(body);
  }
}
