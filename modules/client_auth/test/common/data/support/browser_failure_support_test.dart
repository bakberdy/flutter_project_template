import 'package:client_auth/src/common/data/support/browser_failure_support.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Talker talker;
  late BrowserFailureSupport support;

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    support = BrowserFailureSupport(talker);
  });

  Future<Failure> failureOf(Object error) =>
      support.failureOf(error, StackTrace.current, source: 'test');

  String log() =>
      talker.history.map((entry) => entry.generateTextMessage()).join('\n');

  test('an error of the browser is written with what explains it', () async {
    await failureOf(
      FlutterAppAuthPlatformException(
        code: 'authorize_failed',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
          type: 'org.openid.appauth.oauth_authorization',
          code: '-2',
          error: 'invalid_request',
          errorDescription: 'Invalid redirect address',
        ),
      ),
    );

    expect(
      log(),
      allOf([
        contains('authorize_failed'),
        contains('org.openid.appauth.oauth_authorization -2'),
        contains('invalid_request Invalid redirect address'),
      ]),
    );
  });

  test('the code of an answer never reaches the log', () async {
    // What AppAuth says about an answer to another request on iOS: it prints
    // the whole answer.
    const answer =
        'State mismatch, expecting a but got b in authorization '
        'response <OIDAuthorizationResponse: authorizationCode: secret-code>';

    final failure = await failureOf(
      FlutterAppAuthPlatformException(
        code: 'authorize_and_exchange_code_failed',
        message: 'Failed to authorize: $answer',
        legacyDetails: const {'error_debug_description': answer},
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
          type: 'org.openid.appauth.oauth_authorization',
          code: '-61439',
          errorDebugDescription: answer,
          rootCauseDebugDescription: answer,
        ),
      ),
    );

    expect(failure, isA<UnknownFailure>());
    expect(log(), contains('-61439'));
    expect(log(), isNot(contains('secret-code')));
  });

  test('a closed browser is not worth a line', () async {
    final failure = await failureOf(
      FlutterAppAuthUserCancelledException(
        code: 'authorize_failed',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
      ),
    );

    expect(failure, isA<BrowserSignInCancelledFailure>());
    expect(log(), isEmpty);
  });
}
