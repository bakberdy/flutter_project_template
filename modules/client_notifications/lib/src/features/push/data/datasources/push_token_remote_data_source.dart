import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// `notifications_register_push_token` / `notifications_delete_push_token`
/// of the `/v1` contract.
abstract interface class PushTokenRemoteDataSource {
  Future<void> register(DataMap body);

  Future<void> delete();
}

@Singleton(as: PushTokenRemoteDataSource)
class PushTokenRemoteDataSourceImpl implements PushTokenRemoteDataSource {
  PushTokenRemoteDataSourceImpl(@Named('protectedApiClient') this._client);

  static const path = '/v1/notifications/push-tokens/current';

  final ApiClient _client;

  @override
  Future<void> register(DataMap body) async {
    await _client.put<DataMap>(path, data: body);
  }

  @override
  Future<void> delete() async {
    await _client.delete<DataMap>(path);
  }
}
