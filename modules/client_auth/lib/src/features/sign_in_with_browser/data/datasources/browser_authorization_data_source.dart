import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:shared/shared.dart';

/// The authorization code flow with PKCE in the system browser (RFC 8252).
abstract interface class BrowserAuthorizationDataSource {
  /// The tokens of the person who signed in, or registered when [mode] asks
  /// for registration.
  ///
  /// Throws a `FlutterAppAuthUserCancelledException` when they close the
  /// browser, a `FlutterAppAuthPlatformException` when there is no browser or
  /// the flow fails, and a `DioException` when the addresses of the realm
  /// cannot be read.
  Future<SessionTokensModel> authorize(SignInMode mode);
}
