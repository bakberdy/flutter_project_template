import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/domain/entities/linked_account.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/account_link_not_allowed_failure.dart';
import 'package:client_auth/src/common/domain/failures/link_token_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/features/account_link/presentation/screens/phone_verification_link_screen.dart';
import 'package:client_auth/src/features/phone_verification/presentation/screens/phone_verification_code_screen.dart';
import 'package:client_auth/src/features/phone_verification/presentation/screens/phone_verification_phone_screen.dart';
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
import '../../../../support/phone_verification_harness.dart';

void main() {
  usePackageAssets();
  setUpAll(PhoneVerificationHarness.setUpAll);

  late PhoneVerificationHarness harness;

  setUp(() => harness = PhoneVerificationHarness());
  tearDown(() => harness.dispose());

  final link = PhoneLinkRequired(
    linkToken: 'l' * 40,
    linkExpiresAt: DateTime.utc(2026, 11, 28, 10, 10),
    existingAccount: const LinkedAccount(
      userId: 'user-a',
      displayName: 'Aigerim',
      isDeleted: false,
    ),
  );

  void answerRequest() =>
      when(() => harness.repository.requestCode(any()))
          .thenAnswer((_) async => Right(smsCodeRequest(clock.now())));

  void answerVerify(Either<Failure, PhoneVerificationOutcome> result) =>
      when(() => harness.repository.verify(any()))
          .thenAnswer((_) async => result);

  Future<void> enterNumber(WidgetTester tester) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(DsPhoneField),
        matching: find.byType(EditableText),
      ),
      '2025550143',
    );
    await tester.tap(find.widgetWithText(DsButton, 'Get code'));
    await tester.pumpAndSettle();
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(DsOtpInput),
        matching: find.byType(EditableText),
      ),
      code,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> tapBack(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Back').last);
    await tester.pumpAndSettle();
  }

  bool refreshedUser(PhoneVerificationHarness harness) =>
      harness.navigation.sent.firstOrNull is RefreshUserCommand;

  testWidgets('a verified account passes the gate with no UI', (
    tester,
  ) async {
    harness.user = User(
      id: 'user-a',
      email: '',
      status: UserStatus.active,
      isVerified: true,
      createdAt: DateTime.utc(2026, 11),
    );
    await harness.pump(tester);

    expect(await harness.ensureVerified(tester), isTrue);
    expect(find.byType(PhoneVerificationPhoneScreen), findsNothing);
    verifyZeroInteractions(harness.repository);
  });

  testWidgets('a signed-out person is refused by the gate without UI', (
    tester,
  ) async {
    harness.user = null;
    await harness.pump(tester);

    expect(await harness.ensureVerified(tester), isFalse);
    expect(find.byType(PhoneVerificationPhoneScreen), findsNothing);
  });

  testWidgets('phone and code (000000): verified, user refreshed', (
    tester,
  ) async {
    answerRequest();
    answerVerify(const Right(PhoneVerified()));
    await harness.pump(tester);

    final result = harness.gate.ensureVerified();
    await tester.pumpAndSettle();
    expect(find.byType(PhoneVerificationPhoneScreen), findsOneWidget);

    await enterNumber(tester);
    expect(find.byType(PhoneVerificationCodeScreen), findsOneWidget);
    await enterCode(tester, '000000');
    // Before settling: the snackbar's 4 s countdown would run out.
    expect(find.text('Your phone number is confirmed'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(await result, isTrue);
    expect(find.text('Host'), findsOneWidget);
    expect(refreshedUser(harness), isTrue);
    final params =
        verify(() => harness.repository.verify(captureAny())).captured.single
            as VerifySmsCodeParams;
    expect(params.code, '000000');
    final phone =
        verify(() => harness.repository.requestCode(captureAny()))
                .captured
                .single
            as PhoneNumber;
    expect(phone.e164, '+12025550143');
  });

  testWidgets('a wrong code is shown under the field, as in 101.2', (
    tester,
  ) async {
    answerRequest();
    answerVerify(
      const Left(OtpCodeInvalidFailure(attemptsLeft: 2, source: 'test')),
    );
    await harness.pump(tester);
    final result = harness.gate.ensureVerified();
    await tester.pumpAndSettle();
    await enterNumber(tester);

    await enterCode(tester, '111111');

    expect(find.text('Wrong code. 2 attempts left.'), findsOneWidget);
    expect(find.byType(PhoneVerificationCodeScreen), findsOneWidget);

    // Backing out of the flow answers the gate with false.
    await tapBack(tester);
    await tester.pumpAndSettle();
    await tapBack(tester);
    await tester.pumpAndSettle();
    expect(await result, isFalse);
    expect(refreshedUser(harness), isFalse);
  });

  testWidgets('backing out of the phone step answers false', (tester) async {
    await harness.pump(tester);
    final result = harness.gate.ensureVerified();
    await tester.pumpAndSettle();

    await tapBack(tester);
    await tester.pumpAndSettle();

    expect(await result, isFalse);
    expect(find.text('Host'), findsOneWidget);
  });

  testWidgets('PHONE_ALREADY_VERIFIED counts as verified', (tester) async {
    when(() => harness.repository.requestCode(any())).thenAnswer(
      (_) async => const Left(PhoneAlreadyVerifiedFailure(source: 'test')),
    );
    await harness.pump(tester);
    final result = harness.gate.ensureVerified();
    await tester.pumpAndSettle();

    await enterNumber(tester);

    expect(await result, isTrue);
    expect(refreshedUser(harness), isTrue);
  });

  testWidgets('a gate whose push throws answers false and stays usable', (
    tester,
  ) async {
    var throwing = true;
    final opened = <String>[];
    final gate = ClientPhoneVerificationGate(
      currentUser: () async => unverifiedUser,
      openPath: (path) async {
        opened.add(path);
        if (throwing) throw StateError('no router');
        return true;
      },
    );

    expect(await gate.ensureVerified(), isFalse);
    throwing = false;

    expect(await gate.ensureVerified(), isTrue);
    expect(opened, [
      ClientAuthPaths.phoneVerification,
      ClientAuthPaths.phoneVerification,
    ]);
  });

  testWidgets('a closed flow (null result) answers false', (tester) async {
    final gate = ClientPhoneVerificationGate(
      currentUser: () async => unverifiedUser,
      openPath: (_) async => null,
    );

    expect(await gate.ensureVerified(), isFalse);
  });

  testWidgets('PHONE_ALREADY_VERIFIED on the code step is verified', (
    tester,
  ) async {
    answerRequest();
    answerVerify(const Left(PhoneAlreadyVerifiedFailure(source: 'test')));
    await harness.pump(tester);
    final result = harness.gate.ensureVerified();
    await tester.pumpAndSettle();

    await enterNumber(tester);
    await enterCode(tester, '000000');
    await tester.pumpAndSettle();

    expect(await result, isTrue);
  });

  testWidgets('calls while the flow is open share one flow', (tester) async {
    await harness.pump(tester);
    final first = harness.gate.ensureVerified();
    final second = harness.gate.ensureVerified();
    await tester.pumpAndSettle();

    expect(find.byType(PhoneVerificationPhoneScreen), findsOneWidget);
    await tapBack(tester);
    await tester.pumpAndSettle();

    expect(await first, isFalse);
    expect(await second, isFalse);
  });

  group('number of another account', () {
    Future<Future<bool>> openLink(WidgetTester tester) async {
      answerRequest();
      answerVerify(Right(link));
      await harness.pump(tester);
      final result = harness.gate.ensureVerified();
      await tester.pumpAndSettle();
      await enterNumber(tester);
      await enterCode(tester, '000000');
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('names the account; confirm links and passes', (
      tester,
    ) async {
      when(() => harness.repository.confirmLink(any()))
          .thenAnswer((_) async => const Right(unit));
      final result = await openLink(tester);

      expect(find.byType(PhoneVerificationLinkScreen), findsOneWidget);
      expect(find.text('Aigerim'), findsOneWidget);
      expect(find.textContaining('account of Aigerim'), findsOneWidget);

      await tester.tap(find.widgetWithText(DsButton, 'Link and continue'));
      await tester.pumpAndSettle();

      verify(() => harness.repository.confirmLink(link.linkToken)).called(1);
      expect(await result, isTrue);
      expect(refreshedUser(harness), isTrue);
      expect(find.text('Host'), findsOneWidget);
    });

    testWidgets('PHONE_ALREADY_VERIFIED on confirm counts as verified', (
      tester,
    ) async {
      when(() => harness.repository.confirmLink(any())).thenAnswer(
        (_) async => const Left(PhoneAlreadyVerifiedFailure(source: 'test')),
      );
      final result = await openLink(tester);

      await tester.tap(find.widgetWithText(DsButton, 'Link and continue'));
      await tester.pumpAndSettle();

      expect(await result, isTrue);
      expect(refreshedUser(harness), isTrue);
    });

    testWidgets('backing out of the link screen frees the code step', (
      tester,
    ) async {
      await openLink(tester);
      expect(find.textContaining('signed in to that account'), findsOneWidget);

      unawaited(
        AutoRouter.of(tester.element(find.byType(PhoneVerificationLinkScreen)))
            .maybePop(),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PhoneVerificationCodeScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(DsButton, 'Continue'));
      await tester.pumpAndSettle();

      verify(() => harness.repository.verify(any())).called(2);
      expect(find.byType(PhoneVerificationLinkScreen), findsOneWidget);
    });

    testWidgets('Cancel: not verified, nothing linked', (tester) async {
      final result = await openLink(tester);

      await tester.tap(find.widgetWithText(DsButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      verifyNever(() => harness.repository.confirmLink(any()));
      expect(refreshedUser(harness), isFalse);
    });

    testWidgets('LINK_TOKEN_INVALID: message, verification restarts', (
      tester,
    ) async {
      when(() => harness.repository.confirmLink(any())).thenAnswer(
        (_) async => const Left(LinkTokenInvalidFailure(source: 'test')),
      );
      await openLink(tester);

      await tester.tap(find.widgetWithText(DsButton, 'Link and continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(
        find.text(
          'The confirmation has expired. Enter your phone number again.',
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(find.byType(PhoneVerificationPhoneScreen), findsOneWidget);
      expect(find.byType(PhoneVerificationLinkScreen), findsNothing);
    });

    testWidgets('ACCOUNT_LINK_NOT_ALLOWED: message, not verified', (
      tester,
    ) async {
      when(() => harness.repository.confirmLink(any())).thenAnswer(
        (_) async => const Left(AccountLinkNotAllowedFailure(source: 'test')),
      );
      final result = await openLink(tester);

      await tester.tap(find.widgetWithText(DsButton, 'Link and continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('These accounts cannot be linked.'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(refreshedUser(harness), isFalse);
    });
  });

  group('phone verification accessibility', () {
    testWidgets(
      'PhoneVerificationPhoneScreen meets the accessibility guidelines',
      (tester) async {
        await harness.pump(tester);
        unawaited(harness.gate.ensureVerified());
        await tester.pumpAndSettle();

        await expectAccessibilityGuidelines(tester);
      },
    );

    testWidgets(
      'PhoneVerificationPhoneScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await harness.pump(tester);
        unawaited(harness.gate.ensureVerified());
        await tester.pumpAndSettle();

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PhoneVerificationCodeScreen meets the accessibility guidelines',
      (tester) async {
        answerRequest();
        await harness.pump(tester);
        unawaited(harness.gate.ensureVerified());
        await tester.pumpAndSettle();
        await enterNumber(tester);

        await expectAccessibilityGuidelines(tester);
      },
    );

    testWidgets(
      'PhoneVerificationCodeScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        answerRequest();
        await harness.pump(tester);
        unawaited(harness.gate.ensureVerified());
        await tester.pumpAndSettle();
        await enterNumber(tester);

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PhoneVerificationLinkScreen meets the accessibility guidelines',
      (tester) async {
        answerRequest();
        answerVerify(Right(link));
        await harness.pump(tester);
        unawaited(harness.gate.ensureVerified());
        await tester.pumpAndSettle();
        await enterNumber(tester);
        await enterCode(tester, '000000');
        await tester.pumpAndSettle();

        await expectAccessibilityGuidelines(tester);
      },
    );

    testWidgets(
      'PhoneVerificationLinkScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        answerRequest();
        answerVerify(Right(link));
        await harness.pump(tester);
        unawaited(harness.gate.ensureVerified());
        await tester.pumpAndSettle();
        await enterNumber(tester);
        await enterCode(tester, '000000');
        await tester.pumpAndSettle();

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
