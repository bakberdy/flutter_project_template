part of 'pending_intent_bloc.dart';

@freezed
sealed class PendingIntentState with _$PendingIntentState {
  const factory PendingIntentState({
    @Default(StateStatus.initial()) StateStatus status,

    /// What the last resume found; null before the first one finishes.
    PendingResolution? resolution,
  }) = _PendingIntentState;
}
