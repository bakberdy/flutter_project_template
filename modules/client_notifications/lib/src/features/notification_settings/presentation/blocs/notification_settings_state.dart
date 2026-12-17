part of 'notification_settings_bloc.dart';

enum NotificationSettingsStatus { loading, ready, failed }

class NotificationSettingsState extends Equatable {
  const NotificationSettingsState({
    this.status = NotificationSettingsStatus.loading,
    this.data,
    this.saving = const {},
    this.savingMarketing = false,
    this.loadFailure,
    this.failure,
  });

  final NotificationSettingsStatus status;
  final NotificationSettingsData? data;

  /// Keys of the types being saved.
  final Set<String> saving;
  final bool savingMarketing;
  final Failure? loadFailure;

  /// A failed change, shown once.
  final Failure? failure;

  NotificationSettingsState copyWith({
    NotificationSettingsData? data,
    Set<String>? saving,
    bool? savingMarketing,
    Failure? failure,
    bool clearFailure = false,
  }) => NotificationSettingsState(
    status: status,
    data: data ?? this.data,
    saving: saving ?? this.saving,
    savingMarketing: savingMarketing ?? this.savingMarketing,
    loadFailure: loadFailure,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    data,
    saving,
    savingMarketing,
    loadFailure,
    failure,
  ];
}
