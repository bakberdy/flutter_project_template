import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// A received push (contract `NotificationPushPayload`, BRQ-10 R4): only the
/// type, a title, a minimal text and a target.
class PushMessage extends Equatable {
  const PushMessage({
    required this.notificationId,
    required this.type,
    required this.target,
    this.title = '',
    this.body = '',
    this.actions = const [],
  });

  final String? notificationId;
  final NotificationKind type;
  final String title;
  final String body;
  final NotificationTarget target;

  /// Inline actions (`confirm_attendance`, `turn_off_marketing`).
  final List<String> actions;

  @override
  List<Object?> get props => [notificationId, type, title, body, target];
}
