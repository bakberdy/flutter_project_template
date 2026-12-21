import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:shared/shared.dart';

/// The path of the screen a notification or a push target opens; null when
/// the app has no screen for it, and the notification then opens nothing. The
/// template knows the notification settings only: add the targets of the
/// app's own screens here.
String? pathForNotificationTarget(NotificationTarget target) =>
    switch (target.type) {
      NotificationTarget.notificationSettings =>
        ClientNotificationsPaths.settings,
      _ => null,
    };
