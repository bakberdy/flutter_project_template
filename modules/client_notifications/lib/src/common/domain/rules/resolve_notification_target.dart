import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:shared/shared.dart';

/// The path a target opens, or null when the item has nowhere to go. The
/// paths come from the shared path classes.
///
/// - `notification_settings` opens the notification settings.
String? resolveNotificationTarget(NotificationTarget target) =>
    switch (target.type) {
      NotificationTargetType.notificationSettings =>
        ClientNotificationsPaths.settings,
      NotificationTargetType.settings || NotificationTargetType.none => null,
    };
