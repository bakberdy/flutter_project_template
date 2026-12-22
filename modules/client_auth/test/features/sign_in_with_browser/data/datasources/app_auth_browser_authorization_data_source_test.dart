import 'package:client_auth/src/features/sign_in_with_browser/data/datasources/app_auth_browser_authorization_data_source.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockAppAuth extends Mock implements FlutterAppAuth {}

class _FakeRequest extends Fake implements AuthorizationTokenRequest {}

class _MockDiscovery extends Mock implements KeycloakDiscoverySupport {}

const _issuer = 'http://localhost:8180/realms/app';

void main() {
  late _MockAppAuth appAuth;
  late AppAuthBrowserAuthorizationDataSource source;

  setUpAll(() => registerFallbackValue(_FakeRequest()));

  setUp(() {
    appAuth = _MockAppAuth();
    final discovery = _MockDiscovery();
    when(discovery.server).thenAnswer(
      (_) async => const KeycloakServerModel(
        issuer: _issuer,
        authorizationEndpoint: '$_issuer/authorize',
        tokenEndpoint: '$_issuer/token',
        userinfoEndpoint: '$_issuer/userinfo',
        endSessionEndpoint: '$_issuer/logout',
      ),
    );
    source = AppAuthBrowserAuthorizationDataSource(
      appAuth,
      discovery,
      KeycloakConfig(
        issuer: _issuer,
        clientId: 'mobile-app',
        bundleId: 'com.example.app',
        isDevelopment: true,
      ),
    );
  });

  void answer({String? accessToken, String? refreshToken}) =>
      when(() => appAuth.authorizeAndExchangeCode(any())).thenAnswer(
        (_) async => AuthorizationTokenResponse(
          accessToken,
          refreshToken,
          null,
          null,
          null,
          null,
          null,
          null,
        ),
      );

  AuthorizationTokenRequest sent() =>
      verify(() => appAuth.authorizeAndExchangeCode(captureAny()))
              .captured
              .single
          as AuthorizationTokenRequest;

  test('asks for a code with PKCE at the addresses of the realm', () async {
    answer(accessToken: 'access', refreshToken: 'refresh');

    final tokens = await source.authorize(SignInMode.signIn);

    expect(tokens.accessToken, 'access');
    expect(tokens.refreshToken, 'refresh');
    final request = sent();
    expect(request.clientId, 'mobile-app');
    expect(request.redirectUrl, 'com.example.app:/oauth2redirect');
    expect(
      request.serviceConfiguration?.authorizationEndpoint,
      '$_issuer/authorize',
    );
    expect(request.serviceConfiguration?.tokenEndpoint, '$_issuer/token');
    expect(
      request.serviceConfiguration?.endSessionEndpoint,
      '$_issuer/logout',
    );
    expect(
      request.scopes,
      containsAll(['openid', 'offline_access', 'email', 'phone']),
    );
    expect(request.promptValues, isNull);
    expect(request.allowInsecureConnections, isTrue);
  });

  test('registration opens the registration page', () async {
    answer(accessToken: 'access', refreshToken: 'refresh');

    await source.authorize(SignInMode.register);

    expect(sent().promptValues, ['create']);
  });

  test('an answer without a token pair is refused', () async {
    answer(accessToken: 'access');

    await expectLater(
      source.authorize(SignInMode.signIn),
      throwsFormatException,
    );
  });
}
