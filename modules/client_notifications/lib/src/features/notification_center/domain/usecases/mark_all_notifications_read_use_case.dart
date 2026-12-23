import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_reading.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// "Read all": marks every item read. Returns the list shown with every item
/// read and the new unread count. There is no delete.
@lazySingleton
class MarkAllNotificationsReadUseCase
    extends UseCase<NotificationReading, NotificationList> {
  const MarkAllNotificationsReadUseCase(this._repository);

  final NotificationRepository _repository;

  @override
  FutureEither<NotificationReading> call(NotificationList params) async {
    final result = await _repository.markAllRead();
    return result.map((unread) => (list: params.allRead(), unread: unread));
  }
}
