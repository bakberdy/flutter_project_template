import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// One item of the notification center.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.target,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  /// Where the notification leads; null when it leads nowhere.
  final NotificationTarget? target;

  /// Whether it was created on the same calendar day as [now], in the
  /// device's time zone.
  bool isFromDayOf(DateTime now) {
    final created = createdAt.toLocal();
    final day = now.toLocal();
    return created.year == day.year &&
        created.month == day.month &&
        created.day == day.day;
  }

  AppNotification asRead() => AppNotification(
    id: id,
    kind: kind,
    title: title,
    message: message,
    createdAt: createdAt,
    isRead: true,
    target: target,
  );

  @override
  List<Object?> get props => [
    id,
    kind,
    title,
    message,
    createdAt,
    isRead,
    target,
  ];
}
