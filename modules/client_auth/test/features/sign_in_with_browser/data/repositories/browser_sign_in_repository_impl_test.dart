import 'dart:async';

import 'package:client_auth/src/common/data/support/browser_failure_support.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_browser/data/repositories/browser_sign_in_repository_impl.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late FakeBrowserAuthorizationDataSource browser;
  late _MockTokenStorage storage;
  late Lock lock;
  late Talker talker;
  late BrowserSignInRepositoryImpl repository;

  setUp(() {
    browser = FakeBrowserAuthorizationDataSource();
    storage = _MockTokenStorage();
    when(() => storage.saveAccessToken(any())).thenAnswer((_) async {});
    when(() => storage.saveRefreshToken(any())).thenAnswer((_) async {});
    when(storage.clearTokens).thenAnswer((_) async {});
    lock = Lock();
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    repository = BrowserSignInRepositoryImpl(
      browser,
      BrowserFailureSupport(talker),
      storage,
      lock,
    );
  });

  Future<Failure?> failureOfSignIn() async =>
      (await repository.signIn(SignInMode.signIn)).fold(
        (failure) => failure,
        (_) => null,
      );

  FlutterAppAuthPlatformException platformError({
    String code = 'authorize_and_exchange_code_failed',
    String? type,
    String? errorCode,
    String? error,
  }) => FlutterAppAuthPlatformException(
    code: code,
    platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
      type: type,
      code: errorCode,
      error: error,
    ),
  );

  test('keeps the session the browser brought back', () async {
    expect(await failureOfSignIn(), isNull);

    expect(browser.requests, [SignInMode.signIn]);
    verify(() => storage.saveRefreshToken('browser-refresh')).called(1);
    verify(() => storage.saveAccessToken('browser-access')).called(1);
  });

  test(
    'a renewal of the old session does not write into the new one',
    () async {
      String? stored;
      when(() => storage.saveRefreshToken(any())).thenAnswer((call) async {
        stored = call.positionalArguments.first as String;
      });
      final renewed = Completer<void>();
      final renewal = lock.synchronized(() async {
        await renewed.future;
        await storage.saveRefreshToken('old-refresh');
      });

      final signedIn = failureOfSignIn();
      await pumpEventQueue();
      renewed.complete();
      await renewal;

      expect(await signedIn, isNull);
      expect(stored, 'browser-refresh');
    },
  );

  test('registration asks for the registration page', () async {
    await repository.signIn(SignInMode.register);

    expect(browser.requests, [SignInMode.register]);
  });

  test('a closed browser is no error', () async {
    browser.cancelNext();

    expect(await failureOfSignIn(), isA<BrowserSignInCancelledFailure>());
    verifyNever(() => storage.saveRefreshToken(any()));
  });

  test('a device without a browser', () async {
    browser.error = platformError(code: 'no_browser_available');

    expect(await failureOfSignIn(), isA<NoBrowserFailure>());
  });

  // The library reports its own errors with a domain and a code on iOS and
  // with the type "general" (0) and a code on Android.
  for (final (platform, type, code) in [
    ('iOS', 'org.openid.appauth.general', '-5'),
    ('Android', '0', '3'),
  ]) {
    test('no connection on $platform', () async {
      browser.error = platformError(type: type, errorCode: code);

      expect(await failureOfSignIn(), isA<NoConnectionFailure>());
    });
  }

  for (final (platform, type, code) in [
    ('iOS', 'org.openid.appauth.general', '-6'),
    ('Android', '0', '4'),
  ]) {
    test('a failing server on $platform', () async {
      browser.error = platformError(type: type, errorCode: code);

      expect(await failureOfSignIn(), isA<ServiceUnavailableFailure>());
    });
  }

  test('a refusal of the realm', () async {
    browser.error = platformError(
      type: 'org.openid.appauth.oauth_token',
      errorCode: '-61440',
      error: 'invalid_grant',
    );

    expect(await failureOfSignIn(), isA<BrowserSignInRefusedFailure>());
  });

  test('anything else is unknown', () async {
    browser.error = platformError(type: '1', errorCode: '1');

    expect(await failureOfSignIn(), isA<UnknownFailure>());
  });

  test('a half-written session is not kept', () async {
    when(() => storage.saveAccessToken(any())).thenThrow(Exception('full'));

    expect(await failureOfSignIn(), isA<UnknownFailure>());
    verify(storage.clearTokens).called(1);
  });

  test('a wrong setup is written to the log', () async {
    const mismatch = FormatException('another issuer');
    browser.error = mismatch;

    expect(await failureOfSignIn(), isA<InvalidResponseFailure>());
    expect(
      talker.history.map((entry) => entry.exception ?? entry.error),
      contains(mismatch),
    );
  });
}
