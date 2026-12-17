part of 'request_action_bloc.dart';

@freezed
sealed class RequestActionState with _$RequestActionState {
  const factory RequestActionState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The action that runs; its button shows the loading state.
    RequestActionKind? running,

    /// The last action changed the request, so the screen reads it again.
    @Default(false) bool requestChanged,
  }) = _RequestActionState;
}
