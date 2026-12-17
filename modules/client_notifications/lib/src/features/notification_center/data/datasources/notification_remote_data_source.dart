import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The `notifications_*` operations of the `/v1` contract as decoded JSON.
abstract interface class NotificationRemoteDataSource {
  Future<DataMap> list({required int page, required int limit});

  Future<DataMap> markRead(String notificationId);

  Future<DataMap> markAllRead();

  Future<DataMap> unreadCount();
}

@Singleton(as: NotificationRemoteDataSource)
class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  NotificationRemoteDataSourceImpl(@Named('protectedApiClient') this._client);

  final ApiClient _client;

  @override
  Future<DataMap> list({required int page, required int limit}) async {
    final response = await _client.get<DataMap>(
      '/v1/notifications',
      queryParameters: {
        'page_number': page,
        'limit': limit,
        'sorting_method': 'desc',
        'sort_key': 'created_at',
      },
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> markRead(String notificationId) async {
    final response = await _client.post<DataMap>(
      '/v1/notifications/${Uri.encodeComponent(notificationId)}/read',
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> markAllRead() async {
    final response = await _client.post<DataMap>('/v1/notifications/read-all');
    return response.data ?? const {};
  }

  @override
  Future<DataMap> unreadCount() async {
    final response = await _client.get<DataMap>(
      '/v1/notifications/unread-count',
    );
    return response.data ?? const {};
  }
}
