part of 'auth_password_bloc.dart';

@freezed
sealed class AuthPasswordState with _$AuthPasswordState {
  const factory AuthPasswordState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set once the sign-in is accepted.
    SignInOutcome? outcome,
  }) = _AuthPasswordState;
}
