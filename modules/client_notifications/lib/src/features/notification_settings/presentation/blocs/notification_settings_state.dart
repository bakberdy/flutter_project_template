part of 'notification_settings_bloc.dart';

class NotificationSettingsState extends Equatable {
  const NotificationSettingsState({
    this.status = const StateStatus.initial(),
    this.settings = const NotificationSettingList([]),
    this.toggleButtons = const {},
    this.retryButton = ButtonStatus.enabled,
    this.failure,
  });

  /// The load. An error keeps its failure while Retry runs.
  final StateStatus status;

  /// The switch of every kind; empty until loaded.
  final NotificationSettingList settings;

  /// The switch of each optional kind: loading while its change is saved.
  final Map<NotificationKind, ButtonStatus> toggleButtons;

  /// Retry on the load error.
  final ButtonStatus retryButton;

  /// A failed change, shown once.
  final Failure? failure;

  NotificationSettingsState copyWith({
    StateStatus? status,
    NotificationSettingList? settings,
    Map<NotificationKind, ButtonStatus>? toggleButtons,
    ButtonStatus? retryButton,
    Failure? failure,
    bool clearFailure = false,
  }) => NotificationSettingsState(
    status: status ?? this.status,
    settings: settings ?? this.settings,
    toggleButtons: toggleButtons ?? this.toggleButtons,
    retryButton: retryButton ?? this.retryButton,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    settings,
    toggleButtons,
    retryButton,
    failure,
  ];
}
