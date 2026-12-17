part of 'auth_code_bloc.dart';

@freezed
sealed class AuthCodeEvent with _$AuthCodeEvent {
  /// Verify the full [code].
  const factory AuthCodeEvent.submitted(String code) = _Submitted;

  /// The code changed: the last verification error no longer applies.
  const factory AuthCodeEvent.edited() = _Edited;

  /// Send a new code to the same number.
  const factory AuthCodeEvent.resendRequested() = _ResendRequested;
}
