import 'dart:async';

import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/data/support/browser_failure_support.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/data/repositories/sign_in_detail_repository_impl.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/failures/change_sign_in_detail_failure.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokenStorage extends Mock implements TokenStorage {}

/// The session the app has before the browser opens.
final _stored = fakeToken(sub: 'user-1', sid: 'app-session');

const _otherAccount = AccountSessionModel(
  accessToken: 'other-access',
  refreshToken: 'other-refresh',
  userId: 'user-2',
  sessionId: 'other-session',
);

void main() {
  late FakeBrowserAuthorizationDataSource browser;
  late _MockTokenStorage storage;
  late Lock lock;
  late Talker talker;
  late SignInDetailRepositoryImpl repository;

  setUp(() {
    browser = FakeBrowserAuthorizationDataSource();
    storage = _MockTokenStorage();
    when(storage.getRefreshToken).thenAnswer((_) async => _stored);
    when(() => storage.saveAccessToken(any())).thenAnswer((_) async {});
    when(() => storage.saveRefreshToken(any())).thenAnswer((_) async {});
    lock = Lock();
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    repository = SignInDetailRepositoryImpl(
      browser,
      BrowserFailureSupport(talker),
      storage,
      lock,
    );
  });

  /// Null when the change was made.
  Future<Failure?> change([SignInDetail detail = SignInDetail.password]) async {
    final result = await repository.change(detail, userId: 'user-1');
    await pumpEventQueue();
    return result.fold((failure) => failure, (_) => null);
  }

  void expectNewSessionKept() {
    verifyInOrder([
      () => storage.saveRefreshToken('browser-refresh'),
      () => storage.saveAccessToken('browser-access'),
    ]);
  }

  void expectStoredSessionKept() {
    verifyNever(() => storage.saveRefreshToken(any()));
    verifyNever(() => storage.saveAccessToken(any()));
    verifyNever(storage.clearTokens);
  }

  String log() =>
      talker.history.map((entry) => entry.generateTextMessage()).join('\n');

  group('the person signed in with their own account', () {
    for (final detail in SignInDetail.values) {
      test('a changed ${detail.name} brings a new session', () async {
        expect(await change(detail), isNull);

        expect(browser.openedPages, [detail]);
        expectNewSessionKept();
      });
    }

    test('Cancel changes nothing, and its new session is kept too', () async {
      browser.outcome = SignInDetailOutcome.cancelled;

      expect(await change(), isA<BrowserSignInCancelledFailure>());

      expectNewSessionKept();
    });

    test('a change the realm did not make is said, and the session is '
        'kept', () async {
      browser.outcome = SignInDetailOutcome.error;

      expect(await change(), isA<SignInDetailNotChangedFailure>());

      expectNewSessionKept();
    });

    test('the session that was replaced is ended', () async {
      await change();

      expect(browser.endedSessions, [_stored]);
    });

    test('a session the browser handed out again is not ended', () async {
      browser.session = const AccountSessionModel(
        accessToken: 'browser-access',
        refreshToken: 'browser-refresh',
        userId: 'user-1',
        sessionId: 'app-session',
      );

      expect(await change(), isNull);

      expectNewSessionKept();
      expect(browser.endedSessions, isEmpty);
    });

    test('a session that may be the same one is not ended', () async {
      when(storage.getRefreshToken).thenAnswer((_) async => 'opaque-token');

      expect(await change(), isNull);

      expectNewSessionKept();
      expect(browser.endedSessions, isEmpty);
    });
  });

  group('the person signed in with another account', () {
    setUp(() => browser.session = _otherAccount);

    test('its session never replaces the one of the app', () async {
      expect(await change(), isA<AnotherAccountChangedFailure>());

      expectStoredSessionKept();
      expect(browser.endedSessions, ['other-refresh']);
    });

    test('and pressed Cancel: nothing happened', () async {
      browser.outcome = SignInDetailOutcome.cancelled;

      expect(await change(), isA<BrowserSignInCancelledFailure>());

      expectStoredSessionKept();
      expect(browser.endedSessions, ['other-refresh']);
    });

    test('and the realm did not make the change', () async {
      browser.outcome = SignInDetailOutcome.error;

      expect(await change(), isA<SignInDetailNotChangedFailure>());

      expectStoredSessionKept();
      expect(browser.endedSessions, ['other-refresh']);
    });
  });

  group('no answer came back', () {
    test(
      'a closed browser is no error: a new e-mail address ends so',
      () async {
        browser.cancelNext();

        expect(
          await change(SignInDetail.email),
          isA<BrowserSignInCancelledFailure>(),
        );

        expectStoredSessionKept();
        expect(browser.endedSessions, isEmpty);
      },
    );

    test('a refusal of the realm', () async {
      browser.error = FlutterAppAuthPlatformException(
        code: 'authorize_failed',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
          error: 'temporarily_unavailable',
        ),
      );

      expect(await change(), isA<BrowserSignInRefusedFailure>());

      expectStoredSessionKept();
    });

    test('a device without a browser', () async {
      browser.error = FlutterAppAuthPlatformException(
        code: 'no_browser_available',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
      );

      expect(await change(), isA<NoBrowserFailure>());
    });
  });

  group('after the page did its work', () {
    test('a failed exchange is no failed change', () async {
      const error = FormatException('another request');
      browser.exchangeError = error;

      expect(await change(), isNull);

      expectStoredSessionKept();
      expect(
        talker.history.map((entry) => entry.exception ?? entry.error),
        contains(error),
      );
    });

    test('a failed write is no failed change and clears nothing', () async {
      when(() => storage.saveAccessToken(any())).thenThrow(Exception('full'));

      expect(await change(), isNull);

      verifyNever(storage.clearTokens);
      // It may still be the one in use.
      expect(browser.endedSessions, isEmpty);
    });

    test('a replaced session that does not end is only written to the log, '
        'without its token', () async {
      browser.endSessionError = const ApiException(
        type: ApiExceptionType.badResponse,
      );

      expect(await change(), isNull);

      expectNewSessionKept();
      expect(log(), contains('An unused session was not ended'));
      expect(log(), isNot(contains(_stored)));
    });

    test('a person who signed out meanwhile stays signed out', () async {
      when(storage.getRefreshToken).thenAnswer((_) async => null);

      expect(await change(), isNull);

      expectStoredSessionKept();
      expect(browser.endedSessions, ['browser-refresh']);
    });
  });

  test('a renewal goes on while the browser is open, and waits while the '
      'new session is stored', () async {
    final steps = <String>[];
    final open = browser.hold = Completer<void>();
    final written = Completer<void>();
    when(() => storage.saveRefreshToken(any())).thenAnswer((_) async {
      await written.future;
      steps.add('new session stored');
    });

    final changed = change();
    await lock.synchronized(
      () => steps.add('renewed while the browser is open'),
    );
    open.complete();
    await pumpEventQueue();
    final renewal = lock.synchronized(
      () => steps.add('renewed with the new one'),
    );
    await pumpEventQueue();
    written.complete();
    await Future.wait([changed, renewal]);

    expect(steps, [
      'renewed while the browser is open',
      'new session stored',
      'renewed with the new one',
    ]);
  });
}
