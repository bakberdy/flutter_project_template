// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/notification_center/data/datasources/notification_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// One item of the notification center as the server keeps it.
class FakeNotification {
  FakeNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    this.title = 'Notification',
    this.message = 'Something happened',
    this.eventTitle,
    this.targetType = 'none',
    this.eventId,
    this.chatId,
    this.requestId,
    this.decisionId,
    this.isRead = false,
  });

  final String id;

  /// The contract's `NotificationKind` key (`join_request_received` ...).
  final String type;
  final DateTime createdAt;
  final String title;
  final String message;
  final String? eventTitle;

  /// The contract's `NotificationTargetType` key.
  final String targetType;
  final String? eventId;
  final String? chatId;
  final String? requestId;
  final String? decisionId;
  bool isRead;
}

/// `GET /v1/notifications`, `POST /v1/notifications/{id}/read`,
/// `POST /v1/notifications/read-all`, `GET /v1/notifications/unread-count`
/// (BRQ-10 S3, R6). Plays the server's rules:
/// - only a signed-in viewer is let in (`UNAUTHORIZED` 401 otherwise);
/// - the list is the last 30 days, newest first, paged (`has_next`);
/// - the unread count is the Notifications tab badge: N9 chat items are not
///   counted (R6, AC17);
/// - an unknown id is `NOTIFICATION_NOT_FOUND` 404.
///
/// Starts empty; seed with [seed] or [add].
class FakeNotificationRemoteDataSource implements NotificationRemoteDataSource {
  FakeNotificationRemoteDataSource(this._session, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ClientViewerSession _session;
  final DateTime Function() _now;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'notifications.list';
  static const markReadOp = 'notifications.mark_read';
  static const markAllReadOp = 'notifications.mark_all_read';
  static const unreadCountOp = 'notifications.unread_count';

  /// The retention of the center (BRQ-10 R6).
  static const retention = Duration(days: 30);

  final List<FakeNotification> _items = [];

  /// Every item the server holds, in the order added.
  List<FakeNotification> get items => List.unmodifiable(_items);

  /// The ids marked read through `mark_read`, in order.
  final List<String> markedRead = [];

  /// Replaces what the server holds.
  void seed(Iterable<FakeNotification> items) {
    _items
      ..clear()
      ..addAll(items);
  }

  /// Adds one item and returns it. [createdAt] defaults to now; use
  /// [ago] for "two days ago".
  FakeNotification add({
    String? id,
    String type = 'event_changed',
    String title = 'The event changed',
    String message = 'The start time moved',
    String? eventTitle = 'Sunday hike',
    String targetType = 'event',
    String? eventId = 'e-1',
    String? chatId,
    String? requestId,
    String? decisionId,
    bool isRead = false,
    DateTime? createdAt,
    Duration ago = Duration.zero,
  }) {
    final item = FakeNotification(
      id: id ?? 'n-${_items.length + 1}',
      type: type,
      title: title,
      message: message,
      eventTitle: eventTitle,
      targetType: targetType,
      eventId: eventId,
      chatId: chatId,
      requestId: requestId,
      decisionId: decisionId,
      isRead: isRead,
      createdAt: createdAt ?? _now().subtract(ago),
    );
    _items.add(item);
    return item;
  }

  /// The unread count the badge shows (without N9 chat items).
  int get badgeCount => _items
      .where((item) => !item.isRead && item.type != 'chat_message')
      .length;

  void _requireSignedIn(String method, String path) {
    if (_session.viewer.isSignedIn) return;
    throw fakeClientApiError(
      path: path,
      method: method,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  DataMap _json(FakeNotification item) => {
    'notification_id': item.id,
    'type': item.type,
    'title': item.title,
    'message': item.message,
    'event_title': item.eventTitle,
    'target': {
      'type': item.targetType,
      'event_id': item.eventId,
      'chat_id': item.chatId,
      'request_id': item.requestId,
      'decision_id': item.decisionId,
    },
    'created_at': item.createdAt.toUtc().toIso8601String(),
    'is_read': item.isRead,
  };

  @override
  Future<DataMap> list({required int page, required int limit}) async {
    await FakeCallControl.instance.enter(listOp);
    _requireSignedIn('GET', '/v1/notifications');
    final cutoff = _now().subtract(retention);
    final visible =
        _items.where((item) => !item.createdAt.isBefore(cutoff)).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start = (page - 1) * limit;
    final slice = visible.skip(start).take(limit).toList();
    return {
      'items': slice.map(_json).toList(),
      'pagination': {
        'page_number': page,
        'limit': limit,
        'total': visible.length,
        'has_next': start + slice.length < visible.length,
      },
    };
  }

  @override
  Future<DataMap> markRead(String notificationId) async {
    await FakeCallControl.instance.enter(markReadOp);
    _requireSignedIn('POST', '/v1/notifications/$notificationId/read');
    final index = _items.indexWhere((item) => item.id == notificationId);
    if (index < 0) {
      throw fakeClientApiError(
        path: '/v1/notifications/$notificationId/read',
        method: 'POST',
        statusCode: 404,
        errorCode: 'NOTIFICATION_NOT_FOUND',
      );
    }
    _items[index].isRead = true;
    markedRead.add(notificationId);
    return {'unread_count': badgeCount};
  }

  @override
  Future<DataMap> markAllRead() async {
    await FakeCallControl.instance.enter(markAllReadOp);
    _requireSignedIn('POST', '/v1/notifications/read-all');
    for (final item in _items) {
      item.isRead = true;
    }
    return {'unread_count': 0};
  }

  @override
  Future<DataMap> unreadCount() async {
    await FakeCallControl.instance.enter(unreadCountOp);
    _requireSignedIn('GET', '/v1/notifications/unread-count');
    return {'unread_count': badgeCount};
  }
}
