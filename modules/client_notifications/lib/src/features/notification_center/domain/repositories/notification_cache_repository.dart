import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The first page of the list for one user, kept on the device so the center
/// shows something offline. Keyed by the user so an account switch never
/// shows another person's items. A storage error is a failure; an unreadable
/// value reads as no list.
abstract interface class NotificationCacheRepository {
  FutureEither<List<AppNotification>?> read(String userId);

  FutureEither<Unit> write(String userId, List<AppNotification> items);

  /// Deletes the lists of every user.
  FutureEither<Unit> clear();
}
