part of 'push_prompt_bloc.dart';

class PushPromptState extends Equatable {
  const PushPromptState({
    this.prompt = PushPrompt.none,
    this.enableButton = ButtonStatus.enabled,
    this.settingsButton = ButtonStatus.enabled,
    this.dismissButton = ButtonStatus.enabled,
  });

  final PushPrompt prompt;

  /// "Turn on" in the explanation; loading while the OS dialog is open.
  final ButtonStatus enableButton;

  /// "Open settings" on the denied banner.
  final ButtonStatus settingsButton;

  /// "Not now" in the explanation; disabled while "Turn on" runs.
  final ButtonStatus dismissButton;

  PushPromptState copyWith({
    PushPrompt? prompt,
    ButtonStatus? enableButton,
    ButtonStatus? settingsButton,
    ButtonStatus? dismissButton,
  }) => PushPromptState(
    prompt: prompt ?? this.prompt,
    enableButton: enableButton ?? this.enableButton,
    settingsButton: settingsButton ?? this.settingsButton,
    dismissButton: dismissButton ?? this.dismissButton,
  );

  @override
  List<Object?> get props => [
    prompt,
    enableButton,
    settingsButton,
    dismissButton,
  ];
}
