import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// "Read all": marks every item read and clears the badge. Returns the list
/// shown with every item read. There is no delete.
@lazySingleton
class MarkAllNotificationsReadUseCase
    extends UseCase<NotificationList, NotificationList> {
  MarkAllNotificationsReadUseCase(this._repository, this._unread);

  final NotificationRepository _repository;
  final NotificationUnreadRepository _unread;

  @override
  FutureEither<NotificationList> call(NotificationList params) async {
    final result = await _repository.markAllRead();
    result.fold((_) {}, _unread.setCount);
    return result.map((_) => params.allRead());
  }
}
