import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:injectable/injectable.dart';

/// Push reads and marks items through the center's repository (Story 110.2).
@module
abstract class NotificationReadStateModule {
  @lazySingleton
  NotificationReadState notificationReadState(
    NotificationRepository repository,
  ) => repository;
}
