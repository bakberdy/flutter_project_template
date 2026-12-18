import 'package:client_notifications/src/common/domain/contracts/notification_target_resolver.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// A tap on an item: marks it read, then names the screen it opens. A failed
/// mark never blocks the target; the badge follows the data source's answer.
/// Null means the item leads nowhere.
@lazySingleton
class OpenNotificationUseCase extends UseCase<String?, AppNotification> {
  OpenNotificationUseCase(this._repository, this._unread, this._resolver);

  final NotificationRepository _repository;
  final NotificationUnreadTracker _unread;
  final NotificationTargetResolver _resolver;

  @override
  FutureEither<String?> call(AppNotification params) async {
    if (!params.isRead) {
      final marked = await _repository.markRead(params.id);
      marked.fold((_) {}, _unread.setCount);
    }
    final target = params.target;
    return Right(target == null ? null : _resolver.resolve(target));
  }
}
