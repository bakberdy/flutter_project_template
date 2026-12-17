import 'package:equatable/equatable.dart';

/// The screen an item opens (contract `NotificationTargetType`).
enum NotificationTargetType {
  settings,
  notificationSettings,
  none;

  static NotificationTargetType fromKey(String? key) => switch (key) {
    'settings' => settings,
    'notification_settings' => notificationSettings,
    _ => none,
  };
}

/// A deep-link target.
class NotificationTarget extends Equatable {
  const NotificationTarget({required this.type});

  final NotificationTargetType type;

  @override
  List<Object?> get props => [type];
}
