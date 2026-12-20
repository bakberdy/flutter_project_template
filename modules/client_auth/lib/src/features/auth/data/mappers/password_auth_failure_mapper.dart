import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of the password sign-in to their typed failures
/// by `details.errorCode` (never by message text). Any other code, and every
/// transport failure, stays as it is.
extension PasswordAuthFailureMapper on Failure {
  Failure toPasswordAuthFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'INVALID_CREDENTIALS' => InvalidCredentialsFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
