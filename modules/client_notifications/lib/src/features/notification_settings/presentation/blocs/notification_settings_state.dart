part of 'notification_settings_bloc.dart';

enum NotificationSettingsStatus { loading, ready, failed }

class NotificationSettingsState extends Equatable {
  const NotificationSettingsState({
    this.status = NotificationSettingsStatus.loading,
    this.settings,
    this.saving = const {},
    this.loadFailure,
    this.failure,
  });

  final NotificationSettingsStatus status;

  /// The switch of every kind; null until loaded.
  final List<NotificationSetting>? settings;

  /// The kinds being saved.
  final Set<NotificationKind> saving;
  final Failure? loadFailure;

  /// A failed change, shown once.
  final Failure? failure;

  NotificationSettingsState copyWith({
    List<NotificationSetting>? settings,
    Set<NotificationKind>? saving,
    Failure? failure,
    bool clearFailure = false,
  }) => NotificationSettingsState(
    status: status,
    settings: settings ?? this.settings,
    saving: saving ?? this.saving,
    loadFailure: loadFailure,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, settings, saving, loadFailure, failure];
}
