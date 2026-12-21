part of 'pending_intent_bloc.dart';

@freezed
sealed class PendingIntentEvent with _$PendingIntentEvent {
  /// [user] signed in or registered and is loaded: resolve what was pending.
  /// [actionTypes] are the action types the app knows how to run.
  const factory PendingIntentEvent.resumeRequested({
    required User user,
    required Set<String> actionTypes,
  }) = _ResumeRequested;
}
