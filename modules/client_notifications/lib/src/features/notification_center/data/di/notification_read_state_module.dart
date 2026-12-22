import 'package:client_notifications/src/common/domain/repositories/notification_read_state_repository.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:injectable/injectable.dart';

/// Push reads and marks items through the center's repository.
@module
abstract class NotificationReadStateModule {
  @lazySingleton
  NotificationReadStateRepository notificationReadState(
    NotificationRepository repository,
  ) => repository;
}
