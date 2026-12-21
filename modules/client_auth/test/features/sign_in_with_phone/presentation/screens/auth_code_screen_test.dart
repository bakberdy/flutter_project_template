import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/account_deletion_pending_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/sign_in/presentation/screens/auth_phone_screen.dart';
import 'package:client_auth/src/features/sign_in_with_phone/presentation/screens/auth_code_screen.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';
import '../../../../support/auth_harness.dart';

void main() {
  usePackageAssets();
  setUpAll(AuthHarness.setUpAll);

  late AuthHarness harness;

  setUp(() => harness = AuthHarness());
  tearDown(() => harness.dispose());

  final codeInput = find.descendant(
    of: find.byType(DsOtpInput),
    matching: find.byType(EditableText),
  );

  Future<void> pumpCode(WidgetTester tester, {SmsCodeRequest? request}) =>
      harness.pump(
        tester,
        routes: [
          const AuthPhoneRoute(),
          AuthCodeRoute(
            phone: kzPhone,
            request: request ?? smsCodeRequest(clock.now()),
          ),
        ],
      );

  void answerVerify(Either<Failure, SignInOutcome> result) =>
      when(() => harness.repository.verifySmsCode(any()))
          .thenAnswer((_) async => result);

  void answerRequest(SmsCodeRequestResult Function() answer) =>
      when(() => harness.repository.requestSmsCode(any()))
          .thenAnswer((_) async => answer());

  /// Not pumpAndSettle: a snackbar's countdown would run out first.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(codeInput, code);
    await settle(tester);
  }

  DsOtpResend resend(WidgetTester tester) =>
      tester.widget<DsOtpResend>(find.byType(DsOtpResend));

  String codeText(WidgetTester tester) =>
      tester.widget<EditableText>(codeInput).controller.text;

  testWidgets('resend is disabled for 60 s with a countdown', (
    tester,
  ) async {
    answerRequest(() => Right(smsCodeRequest(clock.now(), id: 'otp-2')));
    await pumpCode(tester);

    expect(resend(tester).status, DsOtpResendStatus.cooldown);
    expect(find.text('Send again in 01:00'), findsOneWidget);
    expect(
      tester
          .widget<DsButton>(
            find.widgetWithText(DsButton, 'Send again in 01:00'),
          )
          .onPressed,
      isNull,
    );

    await tester.pump(const Duration(seconds: 15));
    expect(find.text('Send again in 00:45'), findsOneWidget);

    await tester.pump(const Duration(seconds: 45));
    expect(resend(tester).status, DsOtpResendStatus.ready);
    await tester.tap(find.text('Send the code again'));
    await settle(tester);

    verify(() => harness.repository.requestSmsCode(kzPhone)).called(1);
    // The new code starts a new countdown.
    expect(resend(tester).status, DsOtpResendStatus.cooldown);
    expect(find.text('Send again in 01:00'), findsOneWidget);

    // The new code is the one verified.
    answerVerify(
      const Right(SignedIn(userId: 'user-1', consentRequired: false)),
    );
    await enterCode(tester, '000000');
    final params =
        verify(() => harness.repository.verifySmsCode(captureAny()))
                .captured
                .single
            as VerifySmsCodeParams;
    expect(params.otpRequestId, 'otp-2');
  });

  testWidgets('a pending deletion opens the deletion state with its date', (
    tester,
  ) async {
    answerVerify(
      Left(
        AccountDeletionPendingFailure(
          dueOn: DateTime(2026, 12, 27),
          source: 'test',
        ),
      ),
    );
    await pumpCode(tester);

    await enterCode(tester, '000000');

    expect(harness.openedPaths, [
      ClientProfilePaths.deletionNoticeDue(
        dueOn: DateTime(2026, 12, 27).toIso8601String(),
      ),
    ]);
    expect(harness.navigation.sent.firstOrNull, isNull);
  });

  testWidgets('a wrong code shows the attempts left and is cleared', (
    tester,
  ) async {
    answerVerify(
      const Left(OtpCodeInvalidFailure(attemptsLeft: 2, source: 'test')),
    );
    await pumpCode(tester);

    await enterCode(tester, '123456');

    expect(find.text('Wrong code. 2 attempts left.'), findsOneWidget);
    expect(codeText(tester), isEmpty);
    final params =
        verify(() => harness.repository.verifySmsCode(captureAny()))
                .captured
                .single
            as VerifySmsCodeParams;
    expect(
      params,
      const VerifySmsCodeParams(otpRequestId: 'otp-1', code: '123456'),
    );

    // Typing again clears the error.
    await tester.enterText(codeInput, '1');
    await settle(tester);
    expect(find.text('Wrong code. 2 attempts left.'), findsNothing);
  });

  testWidgets('the last wrong attempt shows no attempts left', (tester) async {
    answerVerify(
      const Left(OtpCodeInvalidFailure(attemptsLeft: 1, source: 'test')),
    );
    await pumpCode(tester);

    await enterCode(tester, '123456');

    expect(find.text('Wrong code. 1 attempt left.'), findsOneWidget);
  });

  testWidgets('an invalidated code asks for a new one, resend enabled', (
    tester,
  ) async {
    answerVerify(const Left(OtpCodeInvalidatedFailure(source: 'test')));
    await pumpCode(tester);

    await enterCode(tester, '123456');

    expect(
      find.text('Too many wrong attempts. Request a new code.'),
      findsOneWidget,
    );
    // Within the 60 s, but the old code is of no use any more.
    expect(resend(tester).status, DsOtpResendStatus.ready);
    expect(
      tester.widget<DsOtpInput>(find.byType(DsOtpInput)).availability,
      DsFieldAvailability.disabled,
    );
  });

  testWidgets('an expired code says so', (tester) async {
    answerVerify(const Left(OtpCodeExpiredFailure(source: 'test')));
    await pumpCode(tester);

    await enterCode(tester, '123456');

    expect(
      find.text('The code has expired. Request a new one.'),
      findsOneWidget,
    );
    expect(resend(tester).status, DsOtpResendStatus.ready);
  });

  testWidgets('an existing account signs in', (tester) async {
    answerVerify(
      const Right(SignedIn(userId: 'user-1', consentRequired: false)),
    );
    await pumpCode(tester);

    await enterCode(tester, '000000');

    expect(
      harness.navigation.sent.firstOrNull,
      isA<AuthenticatedCommand>(),
    );
    expect(harness.openedPaths, isEmpty);
  });

  testWidgets('a new number keeps the token and opens registration', (
    tester,
  ) async {
    final token = RegistrationToken(
      value: 'r' * 40,
      expiresAt: clock.now().add(const Duration(minutes: 30)),
    );
    answerVerify(Right(RegistrationRequired(token: token)));
    await pumpCode(tester);

    await enterCode(tester, '000000');

    expect(harness.openedPaths, [ClientAuthPaths.signUp]);
    expect(harness.registrationTokens.current, token);
    expect(harness.navigation.sent.firstOrNull, isNull);
  });

  testWidgets('a resend limit opens the sheet; Back returns to the number', (
    tester,
  ) async {
    final retryAt = clock.now().add(const Duration(minutes: 30));
    answerRequest(
      () => Left(OtpResendTooEarlyFailure(retryAt: retryAt, source: 'test')),
    );
    await pumpCode(
      tester,
      // Resend allowed already, so the button can be tapped.
      request: smsCodeRequest(clock.now().subtract(const Duration(minutes: 2))),
    );

    await tester.tap(find.text('Send the code again'));
    await settle(tester);

    expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
    expect(find.text('Retry in 30:00'), findsOneWidget);

    await tester.tap(find.text('Back to the phone number'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthOtpLimitSheet), findsNothing);
    expect(find.byType(AuthCodeScreen), findsNothing);
    expect(find.byType(AuthPhoneScreen), findsOneWidget);
  });

  testWidgets('a failed resend shows the delivery error', (tester) async {
    answerRequest(() => const Left(OtpDeliveryFailedFailure(source: 'test')));
    await pumpCode(
      tester,
      request: smsCodeRequest(clock.now().subtract(const Duration(minutes: 2))),
    );

    await tester.tap(find.text('Send the code again'));
    await settle(tester);

    expect(resend(tester).status, DsOtpResendStatus.error);
    expect(
      find.text('We could not send the code. Try again later.'),
      findsOneWidget,
    );
  });

  testWidgets('an unknown verification error shows the generic error', (
    tester,
  ) async {
    answerVerify(Left(backendFailure('ACCOUNT_SOMETHING', statusCode: 403)));
    await pumpCode(tester);

    await enterCode(tester, '000000');

    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
  });

  group('sign-in code step accessibility', () {
    testWidgets('AuthCodeScreen meets the accessibility guidelines', (
      tester,
    ) async {
      await pumpCode(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets(
      'AuthCodeScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpCode(tester);

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
