import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:injectable/injectable.dart';

/// Turns what a page in the browser, or the exchange of its code, throws into
/// a failure and writes it to the log.
@lazySingleton
class BrowserFailureSupport {
  BrowserFailureSupport(this._talker);

  final Talker _talker;

  /// The failure for [error]. It goes to the log too, unless the person only
  /// closed the browser.
  Future<Failure> failureOf(
    Object error,
    StackTrace stackTrace, {
    required String source,
  }) async {
    if (error is FlutterAppAuthUserCancelledException) {
      return BrowserSignInCancelledFailure(source: source);
    }
    // A wrong setup, for example a discovery document of another issuer,
    // would otherwise leave no trace.
    log('Browser sign-in failed', error, stackTrace);
    if (error is FlutterAppAuthPlatformException) {
      return _appAuthFailure(error, source);
    }
    // A response that cannot be read throws an error, not an exception.
    return error is Exception
        ? await error.toFailure(source: source)
        : InvalidResponseFailure(source: source);
  }

  /// Writes [error] to the log under [title].
  void log(String title, Object error, StackTrace stackTrace) {
    if (error is FlutterAppAuthPlatformException) {
      final details = error.platformErrorDetails;
      // The server's words explain a wrong setup (an unknown client or
      // redirect address); they hold no secret. The debug descriptions may
      // hold the code of the answer, so they stay out.
      _talker.warning(
        '$title: ${error.code} ${details.type} ${details.code} '
        '${details.error} ${details.errorDescription}',
      );
      return;
    }
    _talker.warning(title, error, stackTrace);
  }

  Failure _appAuthFailure(FlutterAppAuthPlatformException e, String source) {
    final details = e.platformErrorDetails;
    if (e.code == 'no_browser_available') {
      return NoBrowserFailure(source: source);
    }
    // AppAuth's own errors: a domain and a code on iOS, the type "general"
    // (0) and a code on Android.
    final general =
        details.type == 'org.openid.appauth.general' || details.type == '0';
    if (general && (details.code == '-5' || details.code == '3')) {
      return NoConnectionFailure(source: source);
    }
    if (general && (details.code == '-6' || details.code == '4')) {
      return ServiceUnavailableFailure(source: source);
    }
    if (details.error != null) {
      return BrowserSignInRefusedFailure(source: source);
    }
    return UnknownFailure(source: source);
  }
}
