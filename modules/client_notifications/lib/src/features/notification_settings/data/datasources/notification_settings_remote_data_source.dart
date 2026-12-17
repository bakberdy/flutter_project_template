import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// `notifications_get_settings` / `notifications_update_settings` of the
/// `/v1` contract as decoded JSON.
abstract interface class NotificationSettingsRemoteDataSource {
  Future<DataMap> get();

  Future<DataMap> update(DataMap body);
}

@Singleton(as: NotificationSettingsRemoteDataSource)
class NotificationSettingsRemoteDataSourceImpl
    implements NotificationSettingsRemoteDataSource {
  NotificationSettingsRemoteDataSourceImpl(
    @Named('protectedApiClient') this._client,
  );

  static const path = '/v1/notifications/settings';

  final ApiClient _client;

  @override
  Future<DataMap> get() async {
    final response = await _client.get<DataMap>(path);
    return response.data ?? const {};
  }

  @override
  Future<DataMap> update(DataMap body) async {
    final response = await _client.patch<DataMap>(path, data: body);
    return response.data ?? const {};
  }
}
