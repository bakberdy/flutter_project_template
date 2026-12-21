part of 'notification_settings_bloc.dart';

sealed class NotificationSettingsEvent extends Equatable {
  const NotificationSettingsEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened.
class NotificationSettingsStarted extends NotificationSettingsEvent {
  const NotificationSettingsStarted();
}

/// "Try again" on the load error.
class NotificationSettingsRetried extends NotificationSettingsEvent {
  const NotificationSettingsRetried();
}

/// A switch was tapped.
class NotificationKindToggled extends NotificationSettingsEvent {
  const NotificationKindToggled(this.setting, {required this.enabled});

  final NotificationSetting setting;
  final bool enabled;

  @override
  List<Object?> get props => [setting, enabled];
}

/// The snackbar of a failed change was shown.
class NotificationSettingsNoticeShown extends NotificationSettingsEvent {
  const NotificationSettingsNoticeShown();
}
