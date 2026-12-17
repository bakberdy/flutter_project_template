import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:core/core.dart';

/// Creates the account (`users_register_user`, BRQ-01 S5.5).
abstract interface class RegistrationRepository {
  /// Registers [submission]; on success the session tokens are stored
  /// before it returns the new user's id.
  FutureEither<String> register(RegistrationSubmission submission);
}
