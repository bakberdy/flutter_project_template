import 'package:client_auth/src/common/data/datasources/browser_authorization_data_source.dart';
import 'package:client_auth/src/common/data/models/account_session_model/account_session_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/data/models/sign_in_detail_answer_model/sign_in_detail_answer_model.dart';
import 'package:client_auth/src/common/data/models/token_claims_model/token_claims_model.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The flow with the native AppAuth libraries: it opens the realm's page in
/// `ASWebAuthenticationSession` (iOS) or a Custom Tab (Android) and exchanges
/// the code itself. No password form is part of the app.
@LazySingleton(as: BrowserAuthorizationDataSource)
class AppAuthBrowserAuthorizationDataSource
    implements BrowserAuthorizationDataSource {
  AppAuthBrowserAuthorizationDataSource(
    this._appAuth,
    @Named('publicApiClient') this._client,
    this._discovery,
    this._config,
  );

  final FlutterAppAuth _appAuth;
  final ApiClient _client;
  final KeycloakDiscoverySupport _discovery;
  final KeycloakConfig _config;

  /// `offline_access` keeps the session alive for weeks without use, `phone`
  /// says whether the phone number is verified.
  static const _scopes = [
    'openid',
    'profile',
    'email',
    'phone',
    'offline_access',
  ];

  @override
  Future<SessionTokensModel> authorize(SignInMode mode) async {
    final server = await _server();
    final response = await _askAgainOnce(
      ({required again}) => _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _config.clientId,
          _config.redirectUrl,
          serviceConfiguration: server,
          scopes: _scopes,
          // "Initiating User Registration via OpenID Connect": the
          // registration page instead of the sign-in one. Never again after a
          // registration that ended in another window: it would open an empty
          // form and sign the new account out of the browser.
          promptValues: mode == SignInMode.register && !again
              ? const ['create']
              : null,
          allowInsecureConnections: _config.allowsInsecureConnections,
        ),
      ),
    );
    final accessToken = response.accessToken;
    final refreshToken = response.refreshToken;
    if (accessToken == null || refreshToken == null) {
      throw const FormatException('The answer has no token pair.');
    }
    return SessionTokensModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  @override
  Future<SignInDetailAnswerModel> openDetailPage(SignInDetail detail) async {
    final server = await _server();
    final response = await _askAgainOnce(
      ({required again}) => _appAuth.authorize(
        AuthorizationRequest(
          _config.clientId,
          _config.redirectUrl,
          serviceConfiguration: server,
          scopes: _scopes,
          // An "application initiated action" of Keycloak.
          additionalParameters: {
            'kc_action': switch (detail) {
              SignInDetail.password => 'UPDATE_PASSWORD',
              SignInDetail.email => 'UPDATE_EMAIL',
            },
          },
          allowInsecureConnections: _config.allowsInsecureConnections,
        ),
      ),
    );
    final code = response.authorizationCode;
    final codeVerifier = response.codeVerifier;
    final nonce = response.nonce;
    if (code == null || codeVerifier == null || nonce == null) {
      throw const FormatException('The answer has no code.');
    }
    final status =
        response.authorizationAdditionalParameters?['kc_action_status'];
    return SignInDetailAnswerModel(
      outcome:
          SignInDetailOutcome.values.asNameMap()[status] ??
          SignInDetailOutcome.error,
      code: code,
      codeVerifier: codeVerifier,
      nonce: nonce,
      authorizationEndpoint: server.authorizationEndpoint,
      tokenEndpoint: server.tokenEndpoint,
    );
  }

  @override
  Future<AccountSessionModel> exchange(SignInDetailAnswerModel answer) async {
    final response = await _appAuth.token(
      TokenRequest(
        _config.clientId,
        _config.redirectUrl,
        serviceConfiguration: AuthorizationServiceConfiguration(
          authorizationEndpoint: answer.authorizationEndpoint,
          tokenEndpoint: answer.tokenEndpoint,
        ),
        authorizationCode: answer.code,
        codeVerifier: answer.codeVerifier,
        nonce: answer.nonce,
        allowInsecureConnections: _config.allowsInsecureConnections,
      ),
    );
    final accessToken = response.accessToken;
    final refreshToken = response.refreshToken;
    final idToken = response.idToken;
    if (accessToken == null || refreshToken == null || idToken == null) {
      throw const FormatException('The answer has no tokens.');
    }
    final claims = TokenClaimsModel.tryParse(idToken);
    final userId = claims?.sub;
    // iOS compares the nonce only when it opens the page and exchanges the
    // code in one call.
    if (claims == null || userId == null || claims.nonce != answer.nonce) {
      throw const FormatException('The ID token is not of this request.');
    }
    return AccountSessionModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      sessionId: claims.sid,
    );
  }

  @override
  Future<void> endSession(String refreshToken) async {
    final server = await _discovery.server();
    await _client.post<void>(
      server.endSessionEndpoint,
      data: {'client_id': _config.clientId, 'refresh_token': refreshToken},
      options: const ApiOptions(
        contentType: Headers.formUrlEncodedContentType,
        extra: {ApiConstants.sensitiveRequestExtra: true},
      ),
    );
  }

  /// Runs [ask], and once more when the window of the app was left behind: the
  /// person finished the registration in another window (the link of the
  /// confirmation e-mail). The browser is signed in by then, so the second
  /// answer comes without the sign-in page. A second refusal is final.
  Future<T> _askAgainOnce<T>(
    Future<T> Function({required bool again}) ask,
  ) async {
    try {
      return await ask(again: false);
    } on FlutterAppAuthPlatformException catch (e) {
      if (!_isLeftBehind(e.platformErrorDetails)) rethrow;
      return ask(again: true);
    }
  }

  /// Whether the window ended without an answer to its own request: Keycloak
  /// says `temporarily_unavailable`, or it answers an older request of the app.
  ///
  /// The second one happens because a registration does not replace the cookie
  /// a page starts again from: after a reload it goes on with the sign-in of an
  /// earlier window. AppAuth refuses that answer, because its `state` is not
  /// the one of the request, and it must stay refused: only the answer to a new
  /// request signs in.
  bool _isLeftBehind(FlutterAppAuthPlatformErrorDetails details) =>
      details.error == 'temporarily_unavailable' ||
      // iOS: the domain and the code of a wrong `state`.
      (details.type == 'org.openid.appauth.oauth_authorization' &&
          details.code == '-61439') ||
      // Android gives a wrong `state` and an invalid ID token the same type and
      // code; only the first may be asked again.
      details.errorDescription ==
          'Response state param did not match request state';

  Future<AuthorizationServiceConfiguration> _server() async {
    final server = await _discovery.server();
    return AuthorizationServiceConfiguration(
      authorizationEndpoint: server.authorizationEndpoint,
      tokenEndpoint: server.tokenEndpoint,
      endSessionEndpoint: server.endSessionEndpoint,
    );
  }
}
