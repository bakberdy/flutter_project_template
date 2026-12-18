import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The one [NotificationUnreadTracker] of the app: this module feeds it, the
/// client app's Notifications tab badge listens.
@module
abstract class NotificationUnreadModule {
  @lazySingleton
  NotificationUnreadTracker notificationUnreadTracker() =>
      NotificationUnreadTracker();
}
