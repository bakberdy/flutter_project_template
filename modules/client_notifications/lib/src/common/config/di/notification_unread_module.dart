import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The one [NotificationUnreadTracker] of the app: this module feeds it, the
/// client app's Notifications tab badge listens (Story 110.1).
@module
abstract class NotificationUnreadModule {
  @lazySingleton
  NotificationUnreadTracker notificationUnreadTracker() =>
      NotificationUnreadTracker();
}
