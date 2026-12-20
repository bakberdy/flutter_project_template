part of 'push_prompt_bloc.dart';

sealed class PushPromptEvent extends Equatable {
  const PushPromptEvent();

  @override
  List<Object?> get props => const [];
}

/// The center opened, or the app came back to the foreground.
class PushPromptChecked extends PushPromptEvent {
  const PushPromptChecked();
}

/// "Turn on" in the explanation.
class PushEnablePressed extends PushPromptEvent {
  const PushEnablePressed();
}

/// "Not now", or the banner closed.
class PushPromptDismissed extends PushPromptEvent {
  const PushPromptDismissed();
}

/// "Open settings" on the denied banner.
class PushSettingsPressed extends PushPromptEvent {
  const PushSettingsPressed();
}
