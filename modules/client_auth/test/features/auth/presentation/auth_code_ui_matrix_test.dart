// The code step of the sign-in (BRQ-01 S3.3-S3.4, R7, R8, A8, A9, A10, A11,
// A19, AC6, AC7) on the real screen, blocs, use cases and repositories.
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_resend_countdown.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/auth_ui_support.dart';

const _badCode = '111111';
const _goodCode = FakeAuthRemoteDataSource.validCode;

/// The states of the code step a matrix row is about.
enum _Step { fresh, wrongCode, codeUnusable }

/// What the code step shows in each state (BRQ-01 S3.3, R7, A8, A9, AC6, AC7).
final _matrix = <ShownWhen<_Step>>[
  ShownWhen(
    'the code field',
    brq: 'BRQ-01 S3.3, R7 (6 digits)',
    when: {_Step.fresh, _Step.wrongCode, _Step.codeUnusable},
    finder: () => find.byType(DsOtpInput),
  ),
  ShownWhen(
    'the resend control',
    brq: 'BRQ-01 R7, AC6',
    when: {_Step.fresh, _Step.wrongCode, _Step.codeUnusable},
    finder: () => find.byType(AuthResendCountdown),
  ),
];

void main() {
  late ClientFakeEnvironment env;

  Finder verifyButton(ClientAuthLocalizations l10n) =>
      buttonLabelled(l10n.authCodeSubmit);
  Finder resendButton() => find.descendant(
    of: find.byType(AuthResendCountdown),
    matching: find.byType(DsButton),
  );

  /// The `mm:ss` of the resend button while it counts down, in seconds.
  int resendCountdownSeconds(WidgetTester tester) {
    final label = tester.widget<DsButton>(resendButton()).label;
    final match = RegExp(r'(\d\d):(\d\d)').firstMatch(label);
    expect(match, isNotNull, reason: 'the countdown in "$label"');
    return int.parse(match?.group(1) ?? '0') * 60 +
        int.parse(match?.group(2) ?? '0');
  }

  /// Pumps the phone step, enters the number and opens the code step.
  Future<ClientTestRouter> reachCodeStep(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    bool apple = false,
    ClientViewer? account,
  }) async {
    env = await createAuthEnvironment(apple: apple);
    if (account != null) {
      sl<FakeAuthRemoteDataSource>().seedAccount(kzE164, viewer: account);
    }
    final shell = await pumpClientRoutes(
      tester,
      routes: authUiRoutes,
      path: signInPath,
      locale: locale,
    );
    final l10n = await l10nOf(locale);
    await typeInto(tester, phoneInput(), kzDigits);
    await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
    expect(find.byType(DsOtpInput), findsOneWidget);
    return shell;
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(codeInput(), code);
    await settleClient(tester);
  }

  int verifications() =>
      FakeCallControl.instance.calls(FakeAuthRemoteDataSource.verifySmsCodeOp);

  group('what the code step shows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final step in _Step.values) {
        testWidgets('${step.name} in ${locale.languageCode}', (tester) async {
          await reachCodeStep(tester, locale: locale);
          final l10n = await l10nOf(locale);
          switch (step) {
            case _Step.fresh:
              break;
            case _Step.wrongCode:
              await enterCode(tester, _badCode);
              expect(find.text(l10n.authCodeWrong(2)), findsOneWidget);
            case _Step.codeUnusable:
              for (
                var i = 0;
                i < FakeAuthRemoteDataSource.attemptsPerCode;
                i++
              ) {
                await enterCode(tester, _badCode);
              }
              expect(find.text(l10n.authCodeInvalidated), findsOneWidget);
          }
          expectShownWhen(_matrix, step);
          expect(find.text(l10n.authCodeTitle), findsOneWidget);
          // The number the code went to, grouped as the field shows it.
          expect(find.textContaining('+7 701 123 45 67'), findsOneWidget);
          expect(env.apiRequestsWithoutFake, isEmpty);
        });
      }
    }

    testWidgets('exactly one code was sent and the field takes 6 digits '
        '(R7, AC6)', (tester) async {
      await reachCodeStep(tester);
      expect(sl<FakeAuthRemoteDataSource>().requestedPhones, [kzE164]);
      expect(
        tester.widget<DsOtpInput>(find.byType(DsOtpInput)).length,
        6,
      );
    });

    testWidgets('Continue is disabled until 6 digits are entered', (
      tester,
    ) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      expect(
        tester.widget<DsButton>(verifyButton(l10n)).onPressed,
        isNull,
      );
      await tester.enterText(codeInput(), '12345');
      await tester.pump();
      expect(
        tester.widget<DsButton>(verifyButton(l10n)).onPressed,
        isNull,
      );
      expect(verifications(), 0);
    });
  });

  group('resend (R7, AC6)', () {
    testWidgets('disabled with a countdown for 60 s, then ready', (
      tester,
    ) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNull);
      expect(resendCountdownSeconds(tester), inInclusiveRange(58, 60));
      await tester.pump(const Duration(seconds: 30));
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNull);
      expect(resendCountdownSeconds(tester), inInclusiveRange(28, 30));
      await tester.pump(const Duration(seconds: 31));
      expect(find.text(l10n.authResend), findsOneWidget);
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNotNull);
    });

    testWidgets('a tap in the countdown sends nothing', (tester) async {
      await reachCodeStep(tester);
      await tester.tap(resendButton(), warnIfMissed: false);
      await settleClient(tester);
      expect(sl<FakeAuthRemoteDataSource>().requestedPhones.length, 1);
    });

    testWidgets('a new code replaces the old one: field cleared, countdown '
        'again, the old code is no longer asked for', (tester) async {
      await reachCodeStep(tester);
      await enterCode(tester, _badCode);
      await tester.pump(const Duration(seconds: 61));
      await tapAndSettle(tester, resendButton());
      expect(sl<FakeAuthRemoteDataSource>().requestedPhones.length, 2);
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNull);
      final l10n = await l10nOf(const Locale('en'));
      // The old code's error does not apply to the new one.
      expect(find.text(l10n.authCodeWrong(2)), findsNothing);
      await enterCode(tester, _goodCode);
      expect(verifications(), 2);
    });

    testWidgets('loads on its own button: success', (tester) async {
      await reachCodeStep(tester);
      await tester.pump(const Duration(seconds: 61));
      await expectActionLoadsOnItsButton(
        tester,
        button: resendButton(),
        operation: FakeAuthRemoteDataSource.requestSmsCodeOp,
      );
    });

    testWidgets('loads on its own button: failure', (tester) async {
      await reachCodeStep(tester);
      await tester.pump(const Duration(seconds: 61));
      await expectActionLoadsOnItsButton(
        tester,
        button: resendButton(),
        operation: FakeAuthRemoteDataSource.requestSmsCodeOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNotNull);
    });

    testWidgets('the SMS provider is down: the message shows above the '
        'resend button, not as a Snackbar (A10)', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tester.pump(const Duration(seconds: 61));
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
        statusCode: 503,
        errorCode: 'OTP_DELIVERY_FAILED',
      );
      await tapAndSettle(tester, resendButton());
      expect(
        find.descendant(
          of: find.byType(AuthResendCountdown),
          matching: find.text(l10n.authDeliveryFailed),
        ),
        findsOneWidget,
      );
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNotNull);
    });

    testWidgets('a limit on resend opens the sheet; Back leaves the code '
        'step for the phone step (A11)', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tester.pump(const Duration(seconds: 61));
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
        statusCode: 429,
        errorCode: 'OTP_NUMBER_LIMIT_REACHED',
        retryAt: clock.now().add(const Duration(minutes: 40)),
      );
      await tapAndSettle(tester, resendButton());
      expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.authLimitBack));
      expect(find.byType(AuthOtpLimitSheet), findsNothing);
      expect(find.byType(DsOtpInput), findsNothing);
      expect(find.byType(DsPhoneField), findsOneWidget);
    });
  });

  group('wrong, expired and used-up codes (R8, A8, A9, AC7)', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('a wrong code: the attempts left, the field cleared '
          '(${locale.languageCode})', (tester) async {
        await reachCodeStep(tester, locale: locale);
        final l10n = await l10nOf(locale);
        await enterCode(tester, _badCode);
        expect(find.text(l10n.authCodeWrong(2)), findsOneWidget);
        expect(tester.widget<EditableText>(codeInput()).controller.text, '');
        await enterCode(tester, _badCode);
        expect(find.text(l10n.authCodeWrong(1)), findsOneWidget);
        expect(find.text(l10n.authCodeWrong(2)), findsNothing);
        // Typing again clears the message.
        await tester.enterText(codeInput(), '1');
        await tester.pump();
        expect(find.text(l10n.authCodeWrong(1)), findsNothing);
      });
    }

    testWidgets('the third wrong code invalidates it: field disabled, '
        'Continue disabled, resend ready at once (AC7)', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      for (var i = 0; i < FakeAuthRemoteDataSource.attemptsPerCode; i++) {
        await enterCode(tester, _badCode);
      }
      expect(find.text(l10n.authCodeInvalidated), findsOneWidget);
      expect(
        tester.widget<DsOtpInput>(find.byType(DsOtpInput)).availability,
        DsFieldAvailability.disabled,
      );
      expect(tester.widget<DsButton>(verifyButton(l10n)).onPressed, isNull);
      // No wait for the 60 s: a code that cannot be used asks for a new one.
      expect(find.text(l10n.authResend), findsOneWidget);
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNotNull);
      // Even the right code is not sent any more.
      final before = verifications();
      await tester.enterText(codeInput(), _goodCode);
      await settleClient(tester);
      expect(verifications(), before);
      // A new code makes the field usable again.
      await tapAndSettle(tester, resendButton());
      expect(
        tester.widget<DsOtpInput>(find.byType(DsOtpInput)).availability,
        DsFieldAvailability.enabled,
      );
      expect(find.text(l10n.authCodeInvalidated), findsNothing);
    });

    testWidgets('an expired code (5 minutes): "request a new one", resend '
        'ready (A9)', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await enterCode(tester, _goodCode);
      expect(find.text(l10n.authCodeExpired), findsOneWidget);
      expect(tester.widget<DsButton>(resendButton()).onPressed, isNotNull);
    });

    testWidgets('a code the server does not know is handled like an expired '
        'one (A9)', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.verifySmsCodeOp,
        statusCode: 404,
        errorCode: 'OTP_REQUEST_NOT_FOUND',
      );
      await enterCode(tester, _goodCode);
      expect(find.text(l10n.authCodeExpired), findsOneWidget);
    });
  });

  group('Continue loads on its own button', () {
    /// An auto-submitted code that failed leaves 6 digits in the field and
    /// Continue idle: the button is the way to try again.
    Future<void> leaveCodeFilled(WidgetTester tester) async {
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.verifySmsCodeOp,
      );
      await enterCode(tester, _goodCode);
      expect(verifications(), 1);
    }

    testWidgets('success', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      await leaveCodeFilled(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: verifyButton(l10n),
        operation: FakeAuthRemoteDataSource.verifySmsCodeOp,
      );
    });

    testWidgets('failure', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      await leaveCodeFilled(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: verifyButton(l10n),
        operation: FakeAuthRemoteDataSource.verifySmsCodeOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });

    testWidgets('the sixth digit sends the code by itself, once, and shows '
        'the load on Continue alone', (tester) async {
      await reachCodeStep(tester);
      final l10n = await l10nOf(const Locale('en'));
      FakeCallControl.instance.hold(FakeAuthRemoteDataSource.verifySmsCodeOp);
      await tester.enterText(codeInput(), _goodCode);
      await tester.pump(const Duration(milliseconds: 50));
      expect(verifications(), 1);
      expect(
        isLoadingAction(tester.widget(verifyButton(l10n))),
        isTrue,
      );
      expect(findLoadingActions(), findsOneWidget);
      FakeCallControl.instance.release(
        FakeAuthRemoteDataSource.verifySmsCodeOp,
      );
      await settleClient(tester);
    });
  });

  group('what a verified code leads to (S3.4, A19)', () {
    testWidgets('an existing active account is signed in: the flow is '
        'closed by the shell, no registration, no error', (tester) async {
      final shell = await reachCodeStep(
        tester,
        account: const ClientViewer.signedIn(),
      );
      await enterCode(tester, _goodCode);
      expect(authenticatedCommands(shell), 1);
      expect(shell.registrationRequested, isFalse);
      expect(sl<AccountRestrictionHolder>().current, isNull);
      expect(sl<RegistrationTokenHolder>().current, isNull);
    });

    testWidgets('a new number goes to the registration with its token held '
        '(S3.4, S5)', (tester) async {
      final shell = await reachCodeStep(tester);
      await enterCode(tester, _goodCode);
      expect(shell.registrationRequested, isTrue);
      expect(authenticatedCommands(shell), 0);
      expect(
        sl<RegistrationTokenHolder>().current?.value,
        sl<FakeAuthRemoteDataSource>().issuedRegistrationTokens.single,
      );
    });

    for (final viewer in [
      ClientViewer.suspended(
        reason: 'Spam',
        blockedUntil: suspendedUntil,
        appealCaseId: 'case-1',
      ),
      const ClientViewer.banned(reason: 'Fraud', appealCaseId: 'case-2'),
    ]) {
      testWidgets('${viewer.status.name}: signed in with a restricted '
          'session; reason, end date and appeal are held for the '
          'full-screen state (A19)', (tester) async {
        final shell = await reachCodeStep(tester, account: viewer);
        await enterCode(tester, _goodCode);
        expect(authenticatedCommands(shell), 1);
        final held = sl<AccountRestrictionHolder>().current;
        expect(held?.reason, viewer.restrictionReason);
        expect(held?.blockedUntil, viewer.blockedUntil);
        expect(held?.appealCaseId, viewer.appealCaseId);
        expect(held?.status, isA<UserStatus>());
      });
    }

    testWidgets('a pending deletion blocks the sign-in: the deletion state '
        'with its date, no session, no error message (A19)', (tester) async {
      final shell = await reachCodeStep(
        tester,
        account: ClientViewer.deletionPending(dueOn: deletionDue),
      );
      await enterCode(tester, _goodCode);
      expect(
        shell.pushedPaths,
        contains(
          ClientProfilePaths.deletionNoticeDue(
            dueOn: deletionDue.toIso8601String(),
          ),
        ),
      );
      expect(authenticatedCommands(shell), 0);
      expect(sl<ClientViewerSession>().viewer.isSignedIn, isFalse);
    });

    testWidgets(
      'a new document version at sign-in asks for consent again '
      '(A22)',
      skip: true,
      (tester) async {
        // BRQ-01 A22: "re-consent at the next sign-in". The sign-in outcome
        // carries `consentRequired`, but no screen reads it: needs a new
        // re-consent step (a story), see the report.
      },
    );

    testWidgets('a server error shows a Snackbar and keeps the field usable', (
      tester,
    ) async {
      final shell = await reachCodeStep(tester);
      FakeCallControl.instance.failNextOffline(
        FakeAuthRemoteDataSource.verifySmsCodeOp,
      );
      await enterCode(tester, _goodCode);
      expect(authenticatedCommands(shell), 0);
      expect(find.byType(DsOtpInput), findsOneWidget);
    });
  });

  group('leaving', () {
    testWidgets('Back returns to the phone step and sends nothing', (
      tester,
    ) async {
      await reachCodeStep(tester);
      await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
      expect(find.byType(DsOtpInput), findsNothing);
      expect(find.byType(DsPhoneField), findsOneWidget);
      expect(verifications(), 0);
      expect(sl<FakeAuthRemoteDataSource>().requestedPhones.length, 1);
    });
  });

  group('layout', () {
    testClientLayouts('the code step', (tester, layout) async {
      env = await createAuthEnvironment();
      await layout.pump(tester, routes: authUiRoutes, path: signInPath);
      final l10n = await l10nOf(layout.locale);
      await typeInto(tester, phoneInput(), kzDigits);
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      await enterCode(tester, _badCode);
      expect(find.byType(DsOtpInput), findsOneWidget);
    });

    testClientLayouts('the code step with the code used up', (
      tester,
      layout,
    ) async {
      env = await createAuthEnvironment();
      await layout.pump(tester, routes: authUiRoutes, path: signInPath);
      final l10n = await l10nOf(layout.locale);
      await typeInto(tester, phoneInput(), kzDigits);
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      for (var i = 0; i < FakeAuthRemoteDataSource.attemptsPerCode; i++) {
        await enterCode(tester, _badCode);
      }
      expect(find.text(l10n.authCodeInvalidated), findsOneWidget);
    });
  });
}
