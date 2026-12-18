import 'package:core/core.dart';

/// The account was created (201) but its session tokens could not be
/// stored on the device: the registration token is used up, so the user
/// signs in to the new account.
final class RegistrationSessionNotSavedFailure extends Failure {
  const RegistrationSessionNotSavedFailure({required super.source});
}
