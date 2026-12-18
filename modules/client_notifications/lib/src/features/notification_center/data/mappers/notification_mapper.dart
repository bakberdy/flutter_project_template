import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';

extension NotificationModelMapper on NotificationModel {
  AppNotification toEntity() => AppNotification(
    id: id,
    kind: NotificationKind.fromKey(kind),
    title: title,
    message: message,
    createdAt: createdAt.toUtc(),
    isRead: isRead,
    target: switch (targetType) {
      final type? => NotificationTarget(type: type, value: targetValue),
      null => null,
    },
  );
}
