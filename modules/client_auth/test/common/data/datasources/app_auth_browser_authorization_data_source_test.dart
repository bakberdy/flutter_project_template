import 'package:client_auth/src/common/data/datasources/app_auth_browser_authorization_data_source.dart';
import 'package:client_auth/src/common/data/models/account_session_model/account_session_model.dart';
import 'package:client_auth/src/common/data/models/sign_in_detail_answer_model/sign_in_detail_answer_model.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockAppAuth extends Mock implements FlutterAppAuth {}

class _MockApiClient extends Mock implements ApiClient {}

class _FakeSignIn extends Fake implements AuthorizationTokenRequest {}

class _FakePage extends Fake implements AuthorizationRequest {}

class _FakeExchange extends Fake implements TokenRequest {}

class _MockDiscovery extends Mock implements KeycloakDiscoverySupport {}

const _issuer = 'http://localhost:8180/realms/app';

const _answer = SignInDetailAnswerModel(
  outcome: SignInDetailOutcome.success,
  code: 'code-1',
  codeVerifier: 'verifier-1',
  nonce: 'nonce-1',
  authorizationEndpoint: '$_issuer/authorize',
  tokenEndpoint: '$_issuer/token',
);

void main() {
  late _MockAppAuth appAuth;
  late _MockApiClient client;
  late _MockDiscovery discovery;
  late AppAuthBrowserAuthorizationDataSource source;

  setUpAll(() {
    registerFallbackValue(_FakeSignIn());
    registerFallbackValue(_FakePage());
    registerFallbackValue(_FakeExchange());
  });

  setUp(() {
    appAuth = _MockAppAuth();
    client = _MockApiClient();
    discovery = _MockDiscovery();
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
      client,
      discovery,
      KeycloakConfig(
        issuer: _issuer,
        clientId: 'mobile-app',
        bundleId: 'com.example.app',
        isDevelopment: true,
      ),
    );
  });

  /// What AppAuth throws for an error the realm sends back to the app.
  FlutterAppAuthPlatformException refusal(String error) =>
      FlutterAppAuthPlatformException(
        code: 'authorize_failed',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(error: error),
      );

  /// What AppAuth throws when it refuses an answer itself.
  FlutterAppAuthPlatformException refusedByAppAuth({
    required String type,
    required String code,
    String? description,
  }) => FlutterAppAuthPlatformException(
    code: 'authorize_and_exchange_code_failed',
    platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
      type: type,
      code: code,
      errorDescription: description,
    ),
  );

  FlutterAppAuthUserCancelledException closed() =>
      FlutterAppAuthUserCancelledException(
        code: 'authorize_failed',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
      );

  /// Gives [answers] one after the other; an exception is thrown.
  Future<T> Function(Invocation) inTurn<T>(List<Object> answers) {
    final left = [...answers];
    return (_) async {
      final next = left.removeAt(0);
      if (next is Exception) throw next;
      return next as T;
    };
  }

  group('signing in', () {
    AuthorizationTokenResponse tokens({
      String? accessToken = 'access',
      String? refreshToken = 'refresh',
    }) => AuthorizationTokenResponse(
      accessToken,
      refreshToken,
      null,
      null,
      null,
      null,
      null,
      null,
    );

    void answer(List<Object> answers) => when(
      () => appAuth.authorizeAndExchangeCode(any()),
    ).thenAnswer(inTurn(answers));

    List<AuthorizationTokenRequest> sent() => verify(
      () => appAuth.authorizeAndExchangeCode(captureAny()),
    ).captured.cast<AuthorizationTokenRequest>();

    test('asks for a code with PKCE at the addresses of the realm', () async {
      answer([tokens()]);

      final session = await source.authorize(SignInMode.signIn);

      expect(session.accessToken, 'access');
      expect(session.refreshToken, 'refresh');
      final request = sent().single;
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
      answer([tokens()]);

      await source.authorize(SignInMode.register);

      expect(sent().single.promptValues, ['create']);
    });

    test('an answer without a token pair is refused', () async {
      answer([tokens(refreshToken: null)]);

      await expectLater(
        source.authorize(SignInMode.signIn),
        throwsFormatException,
      );
    });

    test('a registration that ended in another window signs in with a second '
        'try that asks for no registration', () async {
      answer([refusal('temporarily_unavailable'), tokens()]);

      final session = await source.authorize(SignInMode.register);

      expect(session.accessToken, 'access');
      expect(
        [for (final request in sent()) request.promptValues],
        [
          ['create'],
          null,
        ],
      );
    });

    for (final (platform, error) in [
      (
        'iOS',
        refusedByAppAuth(
          type: 'org.openid.appauth.oauth_authorization',
          code: '-61439',
        ),
      ),
      (
        'Android',
        refusedByAppAuth(
          type: '0',
          code: '9',
          description: 'Response state param did not match request state',
        ),
      ),
    ]) {
      test('a registration whose window answers an older request signs in with '
          'a new one ($platform)', () async {
        answer([error, tokens()]);

        final session = await source.authorize(SignInMode.register);

        expect(session.accessToken, 'access');
        expect(
          [for (final request in sent()) request.promptValues],
          [
            ['create'],
            null,
          ],
        );
      });
    }

    test('there is no third try', () async {
      final last = refusal('temporarily_unavailable');
      answer([refusal('temporarily_unavailable'), last]);

      await expectLater(
        source.authorize(SignInMode.register),
        throwsA(same(last)),
      );

      expect(sent(), hasLength(2));
    });

    test('closing the browser on the second try is a closed browser', () async {
      final last = closed();
      answer([refusal('temporarily_unavailable'), last]);

      await expectLater(
        source.authorize(SignInMode.register),
        throwsA(same(last)),
      );
    });

    for (final (name, error) in [
      ('another refusal', refusal('access_denied')),
      ('a closed browser', closed()),
      (
        'an invalid ID token on iOS',
        refusedByAppAuth(type: 'org.openid.appauth.general', code: '-15'),
      ),
      (
        'an invalid ID token on Android',
        refusedByAppAuth(
          type: '0',
          code: '9',
          description: 'Invalid ID Token',
        ),
      ),
    ]) {
      test('$name is not asked again', () async {
        answer([error]);

        await expectLater(
          source.authorize(SignInMode.register),
          throwsA(same(error)),
        );

        expect(sent(), hasLength(1));
      });
    }
  });

  group('the page of a sign-in detail', () {
    AuthorizationResponse page({
      String? code = 'code-1',
      Map<String, dynamic>? parameters = const {'kc_action_status': 'success'},
    }) => AuthorizationResponse(
      authorizationCode: code,
      codeVerifier: 'verifier-1',
      nonce: 'nonce-1',
      authorizationAdditionalParameters: parameters,
    );

    void answer(List<Object> answers) => when(
      () => appAuth.authorize(any()),
    ).thenAnswer(inTurn(answers));

    List<AuthorizationRequest> sent() => verify(
      () => appAuth.authorize(captureAny()),
    ).captured.cast<AuthorizationRequest>();

    for (final (detail, action) in [
      (SignInDetail.password, 'UPDATE_PASSWORD'),
      (SignInDetail.email, 'UPDATE_EMAIL'),
    ]) {
      test('${detail.name} is a sign-in with $action', () async {
        answer([page()]);

        expect(await source.openDetailPage(detail), _answer);

        final request = sent().single;
        expect(request.additionalParameters, {'kc_action': action});
        expect(request.clientId, 'mobile-app');
        expect(request.redirectUrl, 'com.example.app:/oauth2redirect');
        expect(request.scopes, contains('offline_access'));
        expect(request.promptValues, isNull);
        // Nothing about the person is put into the address.
        expect(request.loginHint, isNull);
      });
    }

    for (final (parameters, outcome) in <(Map<String, dynamic>?, Object)>[
      ({'kc_action_status': 'success'}, SignInDetailOutcome.success),
      ({'kc_action_status': 'cancelled'}, SignInDetailOutcome.cancelled),
      ({'kc_action_status': 'error'}, SignInDetailOutcome.error),
      ({'kc_action_status': 'new-status'}, SignInDetailOutcome.error),
      (const {}, SignInDetailOutcome.error),
      (null, SignInDetailOutcome.error),
    ]) {
      test('$parameters is read as $outcome', () async {
        answer([page(parameters: parameters)]);

        final result = await source.openDetailPage(SignInDetail.password);

        expect(result.outcome, outcome);
      });
    }

    test('an answer without a code is refused', () async {
      answer([page(code: null)]);

      await expectLater(
        source.openDetailPage(SignInDetail.password),
        throwsFormatException,
      );
    });

    test('a page left behind by another window is opened once more', () async {
      answer([refusal('temporarily_unavailable'), page()]);

      expect(await source.openDetailPage(SignInDetail.password), _answer);

      expect(
        [for (final request in sent()) request.additionalParameters],
        [
          {'kc_action': 'UPDATE_PASSWORD'},
          {'kc_action': 'UPDATE_PASSWORD'},
        ],
      );
    });
  });

  group('exchanging the code of such a page', () {
    void answer({
      String? accessToken = 'access',
      String? refreshToken = 'refresh',
      String? idToken,
    }) => when(() => appAuth.token(any())).thenAnswer(
      (_) async => TokenResponse(
        accessToken,
        refreshToken,
        null,
        idToken,
        null,
        null,
        null,
      ),
    );

    test('tells whose session it is', () async {
      answer(
        idToken: fakeToken(sub: 'user-1', sid: 'session-1', nonce: 'nonce-1'),
      );

      expect(
        await source.exchange(_answer),
        const AccountSessionModel(
          accessToken: 'access',
          refreshToken: 'refresh',
          userId: 'user-1',
          sessionId: 'session-1',
        ),
      );
      final request =
          verify(() => appAuth.token(captureAny())).captured.single
              as TokenRequest;
      expect(request.authorizationCode, 'code-1');
      expect(request.codeVerifier, 'verifier-1');
      expect(request.nonce, 'nonce-1');
      expect(request.redirectUrl, 'com.example.app:/oauth2redirect');
      expect(request.serviceConfiguration?.tokenEndpoint, '$_issuer/token');
      // The code goes to the realm that gave it, without another look.
      verifyNever(discovery.server);
    });

    for (final (reason, idToken) in [
      ('answers another request', fakeToken(sub: 'user-1', nonce: 'other')),
      ('names no request', fakeToken(sub: 'user-1')),
      ('names no account', fakeToken(sid: 'session-1', nonce: 'nonce-1')),
      ('cannot be read', 'opaque-token'),
      ('is missing', null),
    ]) {
      test('is refused when the ID token $reason', () async {
        answer(idToken: idToken);

        await expectLater(source.exchange(_answer), throwsFormatException);
      });
    }

    test('is refused without a token pair', () async {
      answer(
        refreshToken: null,
        idToken: fakeToken(sub: 'user-1', nonce: 'nonce-1'),
      );

      await expectLater(source.exchange(_answer), throwsFormatException);
    });
  });

  test(
    'a session is ended with its refresh token, kept out of the log',
    () async {
      when(
        () => client.post<void>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => const ApiResponse<void>(statusCode: 204));

      await source.endSession('refresh-1');

      final [path, data, options] = verify(
        () => client.post<void>(
          captureAny(),
          data: captureAny(named: 'data'),
          options: captureAny(named: 'options'),
        ),
      ).captured;
      expect(path, '$_issuer/logout');
      expect(data, {'client_id': 'mobile-app', 'refresh_token': 'refresh-1'});
      expect(
        (options as ApiOptions).contentType,
        Headers.formUrlEncodedContentType,
      );
      expect(options.extra, {ApiConstants.sensitiveRequestExtra: true});
    },
  );
}
