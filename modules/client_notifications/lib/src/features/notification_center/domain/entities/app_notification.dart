import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// One item of the notification center (contract `NotificationItem`).
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.target,
    required this.createdAt,
    required this.isRead,
    this.eventTitle,
  });

  final String id;
  final NotificationKind type;
  final String title;
  final String message;
  final String? eventTitle;
  final NotificationTarget target;
  final DateTime createdAt;
  final bool isRead;

  AppNotification asRead() => AppNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    eventTitle: eventTitle,
    target: target,
    createdAt: createdAt,
    isRead: true,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    message,
    eventTitle,
    target,
    createdAt,
    isRead,
  ];
}
