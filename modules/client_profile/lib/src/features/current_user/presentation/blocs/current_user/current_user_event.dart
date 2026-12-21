part of 'current_user_bloc.dart';

@Freezed(copyWith: false)
sealed class CurrentUserEvent with _$CurrentUserEvent {
  /// The widget opened: the state follows the held user from now on.
  const factory CurrentUserEvent.started() = CurrentUserStarted;

  /// Load the user again.
  const factory CurrentUserEvent.refreshRequested() =
      CurrentUserRefreshRequested;
}
