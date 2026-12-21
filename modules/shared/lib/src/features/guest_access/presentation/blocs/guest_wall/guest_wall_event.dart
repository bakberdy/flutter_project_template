part of 'guest_wall_bloc.dart';

@freezed
sealed class GuestWallEvent with _$GuestWallEvent {
  /// A button of the wall was pressed: save [destination], then the sign-in
  /// flow opens in [mode].
  const factory GuestWallEvent.signInRequested({
    required PendingDestination destination,
    required SignInMode mode,
  }) = _SignInRequested;
}
