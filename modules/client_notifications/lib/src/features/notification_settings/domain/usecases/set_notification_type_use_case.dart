import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SetNotificationTypeParams extends Equatable {
  const SetNotificationTypeParams({
    required this.setting,
    required this.enabled,
  });

  final NotificationSetting setting;
  final bool enabled;

  @override
  List<Object?> get props => [setting, enabled];
}

/// Turns an optional type on or off (BRQ-10 A2, AC2): a type that is off
/// creates no push and no center item from then on. A mandatory type is
/// never sent off (R1); an unchanged switch sends nothing.
@lazySingleton
class SetNotificationTypeUseCase
    extends UseCase<List<NotificationSetting>?, SetNotificationTypeParams> {
  SetNotificationTypeUseCase(this._settings);

  final NotificationSettingsRepository _settings;

  /// Null when nothing was sent.
  @override
  FutureEither<List<NotificationSetting>?> call(
    SetNotificationTypeParams params,
  ) async {
    final setting = params.setting;
    if (setting.enabled == params.enabled) return const Right(null);
    if (!setting.canDisable && !params.enabled) return const Right(null);
    return _settings.update(key: setting.key, enabled: params.enabled);
  }
}
