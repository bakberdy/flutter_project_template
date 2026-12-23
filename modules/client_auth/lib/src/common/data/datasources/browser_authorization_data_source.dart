import 'package:client_auth/src/common/data/models/account_session_model/account_session_model.dart';
import 'package:client_auth/src/common/data/models/password_page_answer_model/password_page_answer_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:shared/shared.dart';

/// The authorization code flow with PKCE in the system browser (RFC 8252).
///
/// [authorize] and [openPasswordPage] open the browser. They throw a
/// `FlutterAppAuthUserCancelledException` when the person closes it, a
/// `FlutterAppAuthPlatformException` when there is no browser or the flow
/// fails, and a `DioException` when the addresses of the realm cannot be read.
abstract interface class BrowserAuthorizationDataSource {
  /// The tokens of the person who signed in, or registered when [mode] asks
  /// for registration.
  Future<SessionTokensModel> authorize(SignInMode mode);

  /// Opens the page on which a person changes their password. They sign in
  /// there first, with any account: [exchange] tells which one it was.
  Future<PasswordPageAnswerModel> openPasswordPage();

  /// The session the person signed in to on the way to the page of [answer].
  /// Opens no browser. Throws a `FlutterAppAuthPlatformException` when the
  /// exchange fails and a [FormatException] for an answer that names no
  /// account or belongs to another request.
  Future<AccountSessionModel> exchange(PasswordPageAnswerModel answer);

  /// Ends the session of [refreshToken] at the provider: one the app does not
  /// keep. Opens no browser. Throws an `ApiException` when that fails.
  Future<void> endSession(String refreshToken);
}
