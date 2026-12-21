part of 'user_bloc.dart';

@Freezed(copyWith: false)
sealed class UserEvent with _$UserEvent {
  /// The scope opened: the state follows the held user from now on.
  const factory UserEvent.started() = UserStarted;

  /// Load the user again.
  const factory UserEvent.refreshRequested() = UserRefreshRequested;
}
