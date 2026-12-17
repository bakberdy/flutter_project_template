import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the notification center of one user (BRQ-10 S3 step 1, R6, A9):
/// the last 30 days from the server, newest first. The list is kept on the
/// device; when the server cannot be reached the kept list is returned,
/// marked [NotificationList.fromCache]. The Notifications tab badge is the
/// unread count without N9 chat items (AC17).
@lazySingleton
class LoadNotificationsUseCase extends UseCase<NotificationList, String> {
  LoadNotificationsUseCase(this._repository, this._cache, this._unread);

  final NotificationRepository _repository;
  final NotificationCache _cache;
  final NotificationUnreadTracker _unread;

  @override
  FutureEither<NotificationList> call(String userId) async {
    final result = await _repository.list();
    final items = result.fold<List<AppNotification>?>((_) => null, (v) => v);
    if (items != null) {
      // A cache that cannot be written only costs the offline copy.
      await _cache.write(userId, items);
      _unread.setCount(
        items
            .where((i) => !i.isRead && i.type != NotificationKind.chatMessage)
            .length,
      );
      return Right(NotificationList(items: items));
    }
    final kept = (await _cache.read(userId)).getOrElse(() => null);
    if (kept != null) {
      return Right(NotificationList(items: kept, fromCache: true));
    }
    return result.map((_) => const NotificationList(items: []));
  }
}
