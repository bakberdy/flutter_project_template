part of 'guest_wall_bloc.dart';

@freezed
sealed class GuestWallState with _$GuestWallState {
  const factory GuestWallState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The mode of the sign-in flow the last request opens; null before the
    /// first request.
    SignInMode? mode,
  }) = _GuestWallState;
}
