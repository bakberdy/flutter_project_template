part of 'notification_settings_bloc.dart';

sealed class NotificationSettingsEvent extends Equatable {
  const NotificationSettingsEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened, or "Retry".
class NotificationSettingsStarted extends NotificationSettingsEvent {
  const NotificationSettingsStarted();
}

class NotificationTypeToggled extends NotificationSettingsEvent {
  const NotificationTypeToggled(this.setting, {required this.enabled});

  final NotificationSetting setting;
  final bool enabled;

  @override
  List<Object?> get props => [setting, enabled];
}

/// "Recommendations and news" ticked or unticked.
class MarketingConsentToggled extends NotificationSettingsEvent {
  const MarketingConsentToggled({required this.granted});

  final bool granted;

  @override
  List<Object?> get props => [granted];
}

/// The snackbar of a failed change was shown.
class NotificationSettingsNoticeShown extends NotificationSettingsEvent {
  const NotificationSettingsNoticeShown();
}
