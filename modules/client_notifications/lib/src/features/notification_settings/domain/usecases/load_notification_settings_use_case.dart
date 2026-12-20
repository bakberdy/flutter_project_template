import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting_list.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads the switch of every kind of notification.
@lazySingleton
class LoadNotificationSettingsUseCase
    extends UseCase<NotificationSettingList, NoParams> {
  LoadNotificationSettingsUseCase(this._settings);

  final NotificationSettingsRepository _settings;

  @override
  FutureEither<NotificationSettingList> call(NoParams params) async =>
      (await _settings.load()).map(NotificationSettingList.new);
}
