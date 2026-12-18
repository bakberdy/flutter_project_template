import 'package:equatable/equatable.dart';

/// Where a notification leads: a [type] the app knows how to open and an
/// optional [value] such as the id of the thing to show. The module does not
/// open anything itself; a `NotificationTargetResolver` turns the target into
/// a path.
class NotificationTarget extends Equatable {
  const NotificationTarget({required this.type, this.value});

  /// The target `notification_settings` opens the notification settings.
  static const notificationSettings = 'notification_settings';

  final String type;
  final String? value;

  @override
  List<Object?> get props => [type, value];
}
