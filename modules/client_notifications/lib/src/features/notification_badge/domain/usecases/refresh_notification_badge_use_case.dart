import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads the unread count for the Notifications tab badge.
@lazySingleton
class RefreshNotificationBadgeUseCase extends UseCase<int, NoParams> {
  const RefreshNotificationBadgeUseCase(this._repository);

  final NotificationReadStateRepository _repository;

  @override
  FutureEither<int> call(NoParams params) => _repository.unreadCount();
}
