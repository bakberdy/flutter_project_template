import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';

/// The operation of signing in with a username and a password, which needs no
/// session.
///
/// A real implementation calls the server and returns what it answers. A
/// refused request throws an `Exception` (an `ApiException` or a
/// `DioException`) that the app's `ApiErrorInterpreter` turns into a failure
/// with the error code `INVALID_CREDENTIALS` when the username or the
/// password is wrong. A restricted (suspended or banned) account still signs
/// in: the answer carries the restriction.
abstract interface class PasswordAuthRemoteDataSource {
  /// Signs in with [username] (already trimmed) and [password].
  Future<SignedInResult> signIn({
    required String username,
    required String password,
  });
}
