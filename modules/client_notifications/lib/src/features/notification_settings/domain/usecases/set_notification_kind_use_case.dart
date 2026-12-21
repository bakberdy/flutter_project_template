import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting_list.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SetNotificationKindParams extends Equatable {
  const SetNotificationKindParams({
    required this.setting,
    required this.enabled,
  });

  final NotificationSetting setting;
  final bool enabled;

  @override
  List<Object?> get props => [setting, enabled];
}

/// Turns an optional kind on or off: a kind that is off creates no push and no
/// center item from then on. A kind that cannot be disabled is never sent off;
/// an unchanged switch sends nothing.
@lazySingleton
class SetNotificationKindUseCase
    extends UseCase<NotificationSettingList?, SetNotificationKindParams> {
  SetNotificationKindUseCase(this._settings);

  final NotificationSettingsRepository _settings;

  /// Null when nothing was sent.
  @override
  FutureEither<NotificationSettingList?> call(
    SetNotificationKindParams params,
  ) async {
    final setting = params.setting;
    if (setting.enabled == params.enabled) return const Right(null);
    if (!setting.canDisable && !params.enabled) return const Right(null);
    final result = await _settings.update(
      kind: setting.kind,
      enabled: params.enabled,
    );
    return result.map(NotificationSettingList.new);
  }
}
