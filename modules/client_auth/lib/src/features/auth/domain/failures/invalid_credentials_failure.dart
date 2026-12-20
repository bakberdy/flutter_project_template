import 'package:core/core.dart';

/// The username or the password is blank or wrong: found before sending, or
/// `INVALID_CREDENTIALS` from the backend. The answer never says which of the
/// two it was.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure({required super.source, super.details});
}
