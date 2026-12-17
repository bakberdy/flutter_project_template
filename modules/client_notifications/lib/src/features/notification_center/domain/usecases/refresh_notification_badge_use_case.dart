import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the Notifications tab badge (`notifications_get_unread_count`,
/// BRQ-10 R6, AC17). The client app calls it after sign-in and when the app
/// returns to the foreground. A failed read keeps the last count.
@lazySingleton
class RefreshNotificationBadgeUseCase extends UseCase<int, NoParams> {
  RefreshNotificationBadgeUseCase(this._repository, this._unread);

  final NotificationRepository _repository;
  final NotificationUnreadTracker _unread;

  @override
  FutureEither<int> call(NoParams params) async {
    final result = await _repository.unreadCount();
    result.fold((_) {}, _unread.setCount);
    return result;
  }
}
