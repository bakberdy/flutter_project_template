import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:core/core.dart';

/// Reads the contract's `NotificationItem` JSON; an item without an id or a
/// time is dropped.
abstract final class NotificationMapper {
  static AppNotification? item(Map<String, Object?> json) {
    final id = json['notification_id'];
    final createdAt = DateTime.tryParse('${json['created_at']}')?.toUtc();
    if (id is! String || createdAt == null) return null;
    final target =
        (json['target'] as Map?)?.cast<String, Object?>() ?? const {};
    return AppNotification(
      id: id,
      type: NotificationKind.fromKey(json['type'] as String?),
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      eventTitle: json['event_title'] as String?,
      target: NotificationTarget(
        type: NotificationTargetType.fromKey(target['type'] as String?),
        eventId: target['event_id'] as String?,
        chatId: target['chat_id'] as String?,
        requestId: target['request_id'] as String?,
        decisionId: target['decision_id'] as String?,
      ),
      createdAt: createdAt,
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  static List<AppNotification> page(DataMap json) =>
      (json['items'] as List? ?? const [])
          .whereType<Map<dynamic, dynamic>>()
          .map((raw) => item(raw.cast<String, Object?>()))
          .whereType<AppNotification>()
          .toList();

  static bool hasNext(DataMap json) =>
      ((json['pagination'] as Map?)?['has_next'] as bool?) ?? false;
}
