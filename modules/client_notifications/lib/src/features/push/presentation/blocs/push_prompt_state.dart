part of 'push_prompt_bloc.dart';

class PushPromptState extends Equatable {
  const PushPromptState({this.prompt = PushPrompt.none, this.busy = false});

  final PushPrompt prompt;

  /// The OS dialog is open after "Turn on".
  final bool busy;

  PushPromptState copyWith({PushPrompt? prompt, bool? busy}) =>
      PushPromptState(prompt: prompt ?? this.prompt, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [prompt, busy];
}
