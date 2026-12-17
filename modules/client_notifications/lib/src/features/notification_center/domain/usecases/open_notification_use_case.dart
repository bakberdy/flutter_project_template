import 'package:client_notifications/src/common/domain/rules/resolve_notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// A tap on an item (BRQ-10 S3 step 2): marks it read, then names the screen
/// it opens. A failed mark never blocks the target; the badge follows the
/// server's answer. Null means the item has no target.
@lazySingleton
class OpenNotificationUseCase extends UseCase<String?, AppNotification> {
  OpenNotificationUseCase(this._repository, this._unread);

  final NotificationRepository _repository;
  final NotificationUnreadTracker _unread;

  @override
  FutureEither<String?> call(AppNotification params) async {
    if (!params.isRead) {
      final marked = await _repository.markRead(params.id);
      marked.fold((_) {}, _unread.setCount);
    }
    return Right(resolveNotificationTarget(params.target));
  }
}
