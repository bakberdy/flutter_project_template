import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:core/core.dart';

/// Sign-in by username and password. A sign-in stores the tokens before it
/// returns.
abstract interface class PasswordAuthRepository {
  /// Signs in with [credentials] (`auth_sign_in_with_password`).
  FutureEither<SignInOutcome> signIn(PasswordCredentials credentials);
}
