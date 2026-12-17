import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:core/core.dart';

/// `notifications_get_settings` / `notifications_update_settings`.
abstract interface class NotificationSettingsRepository {
  FutureEither<List<NotificationSetting>> load();

  /// Returns every setting after the change.
  FutureEither<List<NotificationSetting>> update({
    required String key,
    required bool enabled,
  });
}
