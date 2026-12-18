import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/models/app_config_model.dart';
import 'package:core/core.dart';

/// THE WORKED EXAMPLE of "Connect your backend": [AppConfigRemoteDataSource]
/// over HTTP, with the client of `core`.
///
/// It asks `GET {path}` and reads this JSON (the example contract: change
/// [fromJson] to the shape of your own server):
///
/// ```json
/// {
///   "versionGate": {
///     "update": "none | optional | required",
///     "latestVersion": "1.4.0",
///     "storeUrl": "https://example.com/app"
///   },
///   "maintenance": {
///     "startsAt": "2026-01-01T10:00:00Z",
///     "endsAt": "2026-01-01T12:00:00Z"
///   }
/// }
/// ```
///
/// Both blocks are optional. The app uses it in place of
/// `SampleAppConfigDataSource` through `useHttpAppConfig` (in the app's
/// `lib/di/connect_backend_example.dart`); `docs/connect-your-backend.md`
/// walks through it.
///
/// A failed request throws an [ApiException]; the repositories turn it into a
/// typed failure, with the [ApiErrorInterpreter] the app registered. An
/// answer that cannot be read throws a [FormatException].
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
    return fromJson(body);
  }

  /// Reads the JSON of the example contract.
  static AppConfigModel fromJson(Map<String, dynamic> json) {
    final gate = json['versionGate'];
    final maintenance = json['maintenance'];
    return AppConfigModel(
      versionGate: gate == null ? null : _gate(_map(gate)),
      maintenance: maintenance == null ? null : _maintenance(_map(maintenance)),
    );
  }

  static VersionGateModel _gate(Map<String, dynamic> json) {
    final latestVersion = json['latestVersion'];
    if (latestVersion is! String) {
      throw const FormatException('versionGate.latestVersion is missing.');
    }
    final storeUrl = json['storeUrl'];
    return VersionGateModel(
      update:
          UpdatePolicy.values.asNameMap()[json['update']] ??
          (throw const FormatException('versionGate.update is unknown.')),
      latestVersion: latestVersion,
      storeUrl: storeUrl is String ? storeUrl : null,
    );
  }

  static MaintenanceModel _maintenance(Map<String, dynamic> json) {
    final startsAt = DateTime.tryParse('${json['startsAt']}');
    final endsAt = DateTime.tryParse('${json['endsAt']}');
    if (startsAt == null || endsAt == null) {
      throw const FormatException('maintenance needs startsAt and endsAt.');
    }
    return MaintenanceModel(startsAt: startsAt, endsAt: endsAt);
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic>
      ? value
      : throw const FormatException('An object was expected.');
}
