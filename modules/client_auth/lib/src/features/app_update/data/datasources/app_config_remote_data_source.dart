import 'package:client_auth/src/features/app_update/data/api/app_config_api.dart';
import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';

/// The `app_configs_get_config` operation of the generated `/v1` client.
abstract interface class AppConfigRemoteDataSource {
  /// The app config. Unless [force] is set, an answer younger than 5
  /// minutes (its `Cache-Control`) is reused, and calls made while a request
  /// runs share it, so the version gate and the maintenance window cost one
  /// request (Story 101.9, D2).
  Future<AppConfigResponse> getConfig({bool force = false});
}

@Singleton(as: AppConfigRemoteDataSource)
class AppConfigRemoteDataSourceImpl implements AppConfigRemoteDataSource {
  AppConfigRemoteDataSourceImpl(this._api);

  static const freshness = Duration(minutes: 5);

  final AppConfigApi _api;

  AppConfigResponse? _cached;
  DateTime? _cachedAt;
  Future<AppConfigResponse>? _inFlight;

  @override
  Future<AppConfigResponse> getConfig({bool force = false}) {
    final cached = _cached;
    final cachedAt = _cachedAt;
    if (!force && cached != null && cachedAt != null) {
      final age = clock.now().difference(cachedAt);
      if (!age.isNegative && age < freshness) return Future.value(cached);
    }
    return _inFlight ??= _fetch().whenComplete(() => _inFlight = null);
  }

  Future<AppConfigResponse> _fetch() async {
    final response = await _api.appConfigs.appConfigsGetConfig();
    _cached = response;
    _cachedAt = clock.now();
    return response;
  }
}
