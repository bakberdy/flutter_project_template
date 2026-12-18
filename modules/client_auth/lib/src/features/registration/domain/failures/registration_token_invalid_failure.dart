import 'package:core/core.dart';

/// The registration token is missing, expired or used
/// (`REGISTRATION_TOKEN_INVALID`): the sign-in starts again.
final class RegistrationTokenInvalidFailure extends Failure {
  const RegistrationTokenInvalidFailure({required super.source, super.details});
}
