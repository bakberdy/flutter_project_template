import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "Read all": marks every item read and clears the badge. There is no
/// delete.
@lazySingleton
class MarkAllNotificationsReadUseCase extends UseCase<int, NoParams> {
  MarkAllNotificationsReadUseCase(this._repository, this._unread);

  final NotificationRepository _repository;
  final NotificationUnreadTracker _unread;

  @override
  FutureEither<int> call(NoParams params) async {
    final result = await _repository.markAllRead();
    result.fold((_) {}, _unread.setCount);
    return result;
  }
}
