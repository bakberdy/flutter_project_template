import 'package:client_notifications/src/common/domain/contracts/notification_target_resolver.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/opened_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class OpenNotificationParams extends Equatable {
  const OpenNotificationParams({required this.shown, required this.tapped});

  /// The list on screen.
  final NotificationList shown;
  final AppNotification tapped;

  @override
  List<Object?> get props => [shown, tapped];
}

/// A tap on an item: marks it read, then names the screen it opens. A failed
/// mark never blocks the target; the badge follows the data source's answer.
/// Returns the list with the item read and the path, null when the item
/// leads nowhere.
@lazySingleton
class OpenNotificationUseCase
    extends UseCase<OpenedNotification, OpenNotificationParams> {
  OpenNotificationUseCase(this._repository, this._unread, this._resolver);

  final NotificationRepository _repository;
  final NotificationUnreadTracker _unread;
  final NotificationTargetResolver _resolver;

  @override
  FutureEither<OpenedNotification> call(OpenNotificationParams params) async {
    final tapped = params.tapped;
    if (!tapped.isRead) {
      final marked = await _repository.markRead(tapped.id);
      marked.fold((_) {}, _unread.setCount);
    }
    final target = tapped.target;
    return Right(
      OpenedNotification(
        list: params.shown.withRead(tapped.id),
        path: target == null ? null : _resolver.resolve(target),
      ),
    );
  }
}
