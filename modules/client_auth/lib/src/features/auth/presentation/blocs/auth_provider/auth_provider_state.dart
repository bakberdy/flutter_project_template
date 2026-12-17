part of 'auth_provider_bloc.dart';

@freezed
sealed class AuthProviderState with _$AuthProviderState {
  const factory AuthProviderState({
    /// The Apple button is shown (iOS only).
    required bool appleAvailable,

    /// The Google button is shown (its client id is configured).
    required bool googleAvailable,

    @Default(StateStatus.initial()) StateStatus status,

    /// The provider of the running or last sign-in.
    IdentityProvider? provider,

    /// Set once a sign-in succeeded.
    SignInOutcome? outcome,
  }) = _AuthProviderState;
}
