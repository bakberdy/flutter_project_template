part of 'auth_code_bloc.dart';

@freezed
sealed class AuthCodeEvent with _$AuthCodeEvent {
  /// Verify the code in the field, when it can be sent.
  const factory AuthCodeEvent.submitted() = _Submitted;

  /// The code now reads [text]: the last verification error no longer
  /// applies.
  const factory AuthCodeEvent.codeChanged(String text) = _CodeChanged;

  /// Send a new code to the same number.
  const factory AuthCodeEvent.resendRequested() = _ResendRequested;
}
