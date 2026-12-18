import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// A received push: its kind, a title, a short text and where it leads. The
/// full content is read from the notification center.
class PushMessage extends Equatable {
  const PushMessage({
    required this.notificationId,
    required this.kind,
    this.target,
    this.title = '',
    this.body = '',
  });

  /// The id of the matching center item, when the provider sends it.
  final String? notificationId;
  final NotificationKind kind;
  final String title;
  final String body;

  /// Where the push leads; null when it leads nowhere.
  final NotificationTarget? target;

  @override
  List<Object?> get props => [notificationId, kind, title, body, target];
}
