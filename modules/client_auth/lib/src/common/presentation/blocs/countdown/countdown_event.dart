part of 'countdown_bloc.dart';

@Freezed(copyWith: false)
sealed class CountdownEvent with _$CountdownEvent {
  /// The widget opened: the countdown ticks from now on.
  const factory CountdownEvent.started() = CountdownStarted;
}
