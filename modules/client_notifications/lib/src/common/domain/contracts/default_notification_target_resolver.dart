import 'package:client_notifications/src/common/domain/contracts/notification_target_resolver.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The resolver the template starts with: it knows the notification settings
/// and nothing else.
@Singleton(as: NotificationTargetResolver)
class DefaultNotificationTargetResolver implements NotificationTargetResolver {
  @override
  String? resolve(NotificationTarget target) => switch (target.type) {
    NotificationTarget.notificationSettings =>
      ClientNotificationsPaths.settings,
    _ => null,
  };
}
