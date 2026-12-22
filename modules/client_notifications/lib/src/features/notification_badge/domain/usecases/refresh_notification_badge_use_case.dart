import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads the Notifications tab badge. The client app calls it after sign-in
/// and when the app returns to the foreground. A failed read keeps the last
/// count.
@lazySingleton
class RefreshNotificationBadgeUseCase extends UseCase<int, NoParams> {
  RefreshNotificationBadgeUseCase(this._repository, this._unread);

  final NotificationReadStateRepository _repository;
  final NotificationUnreadRepository _unread;

  @override
  FutureEither<int> call(NoParams params) async {
    final result = await _repository.unreadCount();
    result.fold((_) {}, _unread.setCount);
    return result;
  }
}
