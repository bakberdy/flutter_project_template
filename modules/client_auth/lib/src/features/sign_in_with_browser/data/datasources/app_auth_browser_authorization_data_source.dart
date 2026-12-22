import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/features/sign_in_with_browser/data/datasources/browser_authorization_data_source.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The flow with the native AppAuth libraries: it opens the realm's page in
/// `ASWebAuthenticationSession` (iOS) or a Custom Tab (Android) and exchanges
/// the code itself. No password form is part of the app.
@keycloakSignIn
@LazySingleton(as: BrowserAuthorizationDataSource)
class AppAuthBrowserAuthorizationDataSource
    implements BrowserAuthorizationDataSource {
  AppAuthBrowserAuthorizationDataSource(
    this._appAuth,
    this._discovery,
    this._config,
  );

  final FlutterAppAuth _appAuth;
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
    final server = await _discovery.server();
    final response = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        _config.clientId,
        _config.redirectUrl,
        serviceConfiguration: AuthorizationServiceConfiguration(
          authorizationEndpoint: server.authorizationEndpoint,
          tokenEndpoint: server.tokenEndpoint,
          endSessionEndpoint: server.endSessionEndpoint,
        ),
        scopes: _scopes,
        // "Initiating User Registration via OpenID Connect": the registration
        // page instead of the sign-in one.
        promptValues: mode == SignInMode.register ? const ['create'] : null,
        allowInsecureConnections: _config.allowsInsecureConnections,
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
}
