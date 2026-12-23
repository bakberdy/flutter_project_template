part of 'push_prompt_bloc.dart';

class PushPromptState extends Equatable {
  const PushPromptState({
    this.prompt = PushPrompt.none,
    this.enableButton = ButtonStatus.enabled,
    this.settingsButton = ButtonStatus.enabled,
    this.dismissButton = ButtonStatus.enabled,
    this.settingsFailure,
  });

  final PushPrompt prompt;

  /// "Turn on" in the explanation; loading while the OS dialog is open.
  final ButtonStatus enableButton;

  /// "Open settings" on the denied banner.
  final ButtonStatus settingsButton;

  /// "Not now" in the explanation; disabled while "Turn on" runs.
  final ButtonStatus dismissButton;

  /// Why the last "Open settings" failed; the next press clears it.
  final Failure? settingsFailure;

  PushPromptState copyWith({
    PushPrompt? prompt,
    ButtonStatus? enableButton,
    ButtonStatus? settingsButton,
    ButtonStatus? dismissButton,
    Failure? settingsFailure,
    bool clearSettingsFailure = false,
  }) => PushPromptState(
    prompt: prompt ?? this.prompt,
    enableButton: enableButton ?? this.enableButton,
    settingsButton: settingsButton ?? this.settingsButton,
    dismissButton: dismissButton ?? this.dismissButton,
    settingsFailure: clearSettingsFailure
        ? null
        : settingsFailure ?? this.settingsFailure,
  );

  @override
  List<Object?> get props => [
    prompt,
    enableButton,
    settingsButton,
    dismissButton,
    settingsFailure,
  ];
}
