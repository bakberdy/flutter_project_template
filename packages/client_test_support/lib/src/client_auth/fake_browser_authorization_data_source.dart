import 'dart:async';

import 'package:client_auth/client_auth.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared/shared.dart';

/// The provider's pages in the browser, answered without a browser: the tokens
/// of a person who signed in, the answer of a page that changes a sign-in
/// detail, or [error] for the next try.
class FakeBrowserAuthorizationDataSource
    implements BrowserAuthorizationDataSource {
  FakeBrowserAuthorizationDataSource({this.onSignedIn});

  /// Called when a sign-in succeeds: the backend then knows the person.
  void Function()? onSignedIn;

  /// The sign-ins that were asked for, oldest first.
  final List<SignInMode> requests = [];

  /// The pages that change a sign-in detail and were opened, oldest first.
  final List<SignInDetail> openedPages = [];

  /// How such a page ends.
  SignInDetailOutcome outcome = SignInDetailOutcome.success;

  /// The session a person signs in to on the way to such a page. By default
  /// it is a new one of the viewer's account.
  AccountSessionModel session = const AccountSessionModel(
    accessToken: 'browser-access',
    refreshToken: 'browser-refresh',
    userId: 'user-1',
    sessionId: 'browser-session',
  );

  /// Thrown when the code of such a page is exchanged.
  Object? exchangeError;

  /// Thrown when a session is ended.
  Object? endSessionError;

  /// The refresh tokens of the sessions the app ended, oldest first.
  final List<String> endedSessions = [];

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
    await _openBrowser();
    onSignedIn?.call();
    return const SessionTokensModel(
      accessToken: 'browser-access',
      refreshToken: 'browser-refresh',
    );
  }

  @override
  Future<SignInDetailAnswerModel> openDetailPage(SignInDetail detail) async {
    openedPages.add(detail);
    await _openBrowser();
    return SignInDetailAnswerModel(
      outcome: outcome,
      code: 'code',
      codeVerifier: 'verifier',
      nonce: 'nonce',
      authorizationEndpoint: 'https://realm.example/authorize',
      tokenEndpoint: 'https://realm.example/token',
    );
  }

  @override
  Future<AccountSessionModel> exchange(SignInDetailAnswerModel answer) async {
    _throwIfSet(exchangeError);
    return session;
  }

  @override
  Future<void> endSession(String refreshToken) async {
    endedSessions.add(refreshToken);
    _throwIfSet(endSessionError);
  }

  Future<void> _openBrowser() async {
    await hold?.future;
    final failure = error;
    error = null;
    _throwIfSet(failure);
  }

  void _throwIfSet(Object? failure) {
    // The test chooses what the library would throw.
    // ignore: only_throw_errors
    if (failure != null) throw failure;
  }
}
