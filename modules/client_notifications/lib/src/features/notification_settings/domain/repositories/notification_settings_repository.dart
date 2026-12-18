import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:core/core.dart';

/// Which kinds of notification the user receives.
abstract interface class NotificationSettingsRepository {
  FutureEither<List<NotificationSetting>> load();

  /// Returns every setting after the change.
  FutureEither<List<NotificationSetting>> update({
    required NotificationKind kind,
    required bool enabled,
  });
}
