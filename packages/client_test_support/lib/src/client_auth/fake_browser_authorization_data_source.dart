import 'dart:async';

import 'package:client_auth/client_auth.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared/shared.dart';

/// The provider's page in the browser, answered without a browser: the tokens
/// of a person who signed in, or [error] for the next try.
class FakeBrowserAuthorizationDataSource
    implements BrowserAuthorizationDataSource {
  FakeBrowserAuthorizationDataSource({this.onSignedIn});

  /// Called when a try succeeds: the backend then knows the person.
  final void Function()? onSignedIn;

  /// What was asked for, oldest first.
  final List<SignInMode> requests = [];

  /// Thrown by the next try, then forgotten.
  Object? error;

  /// While it is set, a try waits until it completes: the browser is open.
  Completer<void>? hold;

  /// The person closes the browser on the next try.
  void cancelNext() => error = FlutterAppAuthUserCancelledException(
    code: 'authorize_and_exchange_code_failed',
    platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
  );

  @override
  Future<SessionTokensModel> authorize(SignInMode mode) async {
    requests.add(mode);
    await hold?.future;
    if (error case final failure?) {
      error = null;
      // The test chooses what the library would throw.
      // ignore: only_throw_errors
      throw failure;
    }
    onSignedIn?.call();
    return const SessionTokensModel(
      accessToken: 'browser-access',
      refreshToken: 'browser-refresh',
    );
  }
}
