import 'package:client_notifications/src/common/domain/entities/notification_target.dart';

/// Turns the target of a notification or a push into the path of a screen.
///
/// An app opens its own screens from notifications by registering its own
/// resolver in the dependency injection in place of
/// `DefaultNotificationTargetResolver`, and returns null for a target it does
/// not know: the notification then opens nothing.
abstract interface class NotificationTargetResolver {
  /// The path to open for [target], or null when it leads nowhere.
  String? resolve(NotificationTarget target);
}
