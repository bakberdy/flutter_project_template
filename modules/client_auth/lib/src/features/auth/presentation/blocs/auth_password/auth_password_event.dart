part of 'auth_password_bloc.dart';

@freezed
sealed class AuthPasswordEvent with _$AuthPasswordEvent {
  /// Sign in with [credentials].
  const factory AuthPasswordEvent.submitted(PasswordCredentials credentials) =
      _Submitted;

  /// A field changed: the last error no longer applies.
  const factory AuthPasswordEvent.edited() = _Edited;
}
