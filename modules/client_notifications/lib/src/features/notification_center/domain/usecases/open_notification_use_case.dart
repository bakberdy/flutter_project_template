import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/opened_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class OpenNotificationParams extends Equatable {
  const OpenNotificationParams({required this.shown, required this.tapped});

  /// The list on screen.
  final NotificationList shown;
  final AppNotification tapped;

  @override
  List<Object?> get props => [shown, tapped];
}

/// A tap on an item: marks it read, then names where it leads. A failed
/// mark never blocks the target. Returns the list with the item read, the
/// target, null when the item leads nowhere, and the new unread count, null
/// when none was read.
@lazySingleton
class OpenNotificationUseCase
    extends UseCase<OpenedNotification, OpenNotificationParams> {
  const OpenNotificationUseCase(this._repository);

  final NotificationRepository _repository;

  @override
  FutureEither<OpenedNotification> call(OpenNotificationParams params) async {
    final tapped = params.tapped;
    final unread = tapped.isRead
        ? null
        : (await _repository.markRead(tapped.id)).toOption().toNullable();
    return Right(
      OpenedNotification(
        list: params.shown.withRead(tapped.id),
        target: tapped.target,
        unread: unread,
      ),
    );
  }
}
