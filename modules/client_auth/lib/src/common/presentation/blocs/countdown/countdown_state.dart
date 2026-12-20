part of 'countdown_bloc.dart';

@freezed
sealed class CountdownState with _$CountdownState {
  const factory CountdownState({
    /// The time left.
    required Countdown countdown,

    /// The button that waits for the countdown: enabled once it is over.
    required ButtonStatus actionButton,
  }) = _CountdownState;
}
