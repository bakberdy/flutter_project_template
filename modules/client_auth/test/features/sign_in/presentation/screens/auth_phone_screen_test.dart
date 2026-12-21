import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/sign_in/presentation/widgets/auth_hero_animation.dart';
import 'package:client_auth/src/features/sign_in_with_phone/presentation/screens/auth_code_screen.dart';
import 'package:clock/clock.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../design_system/test/support/package_assets.dart';
import '../../../../support/auth_harness.dart';
import '../../../../support/keyboard.dart';

void main() {
  usePackageAssets();
  setUpAll(AuthHarness.setUpAll);

  late AuthHarness harness;

  setUp(() => harness = AuthHarness());
  tearDown(() => harness.dispose());

  final phoneInput = find.descendant(
    of: find.byType(DsPhoneField),
    matching: find.byType(EditableText),
  );

  Future<void> enterNumber(WidgetTester tester, String digits) async {
    await tester.enterText(phoneInput, digits);
    await tester.pump();
  }

  /// Not pumpAndSettle: a snackbar's countdown would run out first.
  Future<void> tapGetCode(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(DsButton, 'Get code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  void answerRequest(SmsCodeRequestResult Function() answer) =>
      when(() => harness.repository.requestSmsCode(any()))
          .thenAnswer((_) async => answer());

  testWidgets('starts with the country of the device region', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'KZ');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await harness.pump(tester);

    expect(find.text('+7'), findsOneWidget);
  });

  testWidgets('falls back when the region is not offered', (
    tester,
  ) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'FR');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await harness.pump(tester);

    expect(find.text(DsCountry.fallback.dialCode), findsOneWidget);
  });

  testWidgets('shows the hero and the device region preselected', (
    tester,
  ) async {
    await harness.pump(tester);

    expect(find.byType(AuthHeroAnimation), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('Enter your phone number'), findsOneWidget);
  });

  testWidgets('an incomplete number: inline error, no request', (
    tester,
  ) async {
    await harness.pump(tester);

    await enterNumber(tester, '20255');
    await tapGetCode(tester);

    expect(find.text('Enter the full phone number'), findsOneWidget);
    expect(find.byType(AuthCodeScreen), findsNothing);
    verifyNever(() => harness.repository.requestSmsCode(any()));

    // Editing the number clears the error.
    await enterNumber(tester, '202555');
    expect(find.text('Enter the full phone number'), findsNothing);
  });

  testWidgets('"Get code" stays above the open keyboard', (tester) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await harness.pump(tester);

    await tester.showKeyboard(phoneInput);
    await openKeyboard(tester);

    final button = find.widgetWithText(DsButton, 'Get code');
    expect(gapAboveKeyboard(tester, button), greaterThanOrEqualTo(0));
    expect(button.hitTestable(), findsOneWidget);
  });

  testWidgets('Done on the keyboard hides it and gets the code', (
    tester,
  ) async {
    answerRequest(() => Right(smsCodeRequest(clock.now())));
    await harness.pump(tester);

    await enterNumber(tester, '202 555 0143');
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    verify(() => harness.repository.requestSmsCode(any())).called(1);
    expect(find.byType(AuthCodeScreen), findsOneWidget);
  });

  testWidgets('a valid number opens the code screen', (tester) async {
    answerRequest(() => Right(smsCodeRequest(clock.now())));
    await harness.pump(tester);

    await enterNumber(tester, '202 555 0143');
    await tapGetCode(tester);

    final phone =
        verify(() => harness.repository.requestSmsCode(captureAny()))
                .captured
                .single
            as PhoneNumber;
    expect(phone.e164, '+12025550143');
    expect(find.byType(AuthCodeScreen), findsOneWidget);
    expect(
      find.text('We sent a 6-digit code to +1 202 555 0143'),
      findsOneWidget,
    );
  });

  testWidgets('back from the code step allows a new Get code', (tester) async {
    answerRequest(() => Right(smsCodeRequest(clock.now())));
    await harness.pump(tester);
    await enterNumber(tester, '2025550143');
    await tapGetCode(tester);
    expect(find.byType(AuthCodeScreen), findsOneWidget);
    expect(find.text('We sent a 6-digit code to +1 202 555 0143'), findsOne);

    await harness.router.maybePopTop();
    await tester.pumpAndSettle();
    expect(find.byType(AuthCodeScreen), findsNothing);

    await tapGetCode(tester);
    expect(find.byType(AuthCodeScreen), findsOneWidget);
    verify(() => harness.repository.requestSmsCode(any())).called(2);
  });

  testWidgets('the limit sheet shows the exact retry time and ticks', (
    tester,
  ) async {
    final retryAt = clock.now().add(const Duration(minutes: 59, seconds: 12));
    answerRequest(
      () =>
          Left(OtpNumberLimitReachedFailure(retryAt: retryAt, source: 'test')),
    );
    await harness.pump(tester);
    await enterNumber(tester, '2025550143');
    await tapGetCode(tester);

    expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
    expect(find.text('Too many attempts'), findsOneWidget);
    expect(
      find.text(
        'This number has reached the limit of codes. '
        'You can request a new code at ${_clockTime(retryAt)}.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry in 59:12'), findsOneWidget);
    expect(_button(tester, 'Retry').onPressed, isNull);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Retry in 59:10'), findsOneWidget);

    await tester.pump(const Duration(minutes: 59, seconds: 10));
    expect(find.text('You can request a new code'), findsOneWidget);
    expect(_button(tester, 'Retry').onPressed, isNotNull);

    // Back closes the sheet and keeps the number.
    await tester.tap(find.text('Back to the phone number'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthOtpLimitSheet), findsNothing);
    expect(find.text('202 555 0143'), findsOneWidget);
  });

  testWidgets('Retry on the limit sheet requests a code again', (tester) async {
    final retryAt = clock.now().add(const Duration(seconds: 3));
    var calls = 0;
    answerRequest(() {
      calls++;
      return calls == 1
          ? Left(OtpDeviceLimitReachedFailure(retryAt: retryAt, source: 'test'))
          : Right(smsCodeRequest(clock.now()));
    });
    await harness.pump(tester);
    await enterNumber(tester, '2025550143');
    await tapGetCode(tester);

    expect(
      find.textContaining('This device has requested too many codes.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.widgetWithText(DsButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.byType(AuthCodeScreen), findsOneWidget);
  });

  testWidgets('a provider failure says the code was not sent', (
    tester,
  ) async {
    answerRequest(() => const Left(OtpDeliveryFailedFailure(source: 'test')));
    await harness.pump(tester);
    await enterNumber(tester, '2025550143');
    await tapGetCode(tester);

    expect(
      find.text('We could not send the code. Try again later.'),
      findsOneWidget,
    );
    expect(find.byType(AuthCodeScreen), findsNothing);
  });

  testWidgets('an unknown error code shows the generic error', (tester) async {
    answerRequest(() => Left(backendFailure('SOMETHING_NEW')));
    await harness.pump(tester);
    await enterNumber(tester, '2025550143');
    await tapGetCode(tester);

    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.text('Backend message'), findsNothing);
  });

  group('sign-in phone step accessibility', () {
    testWidgets('AuthPhoneScreen meets the accessibility guidelines', (
      tester,
    ) async {
      await harness.pump(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets(
      'AuthPhoneScreen reflows at 200 % text on a phone width',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await harness.pump(tester);

        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );
  });
}

DsButton _button(WidgetTester tester, String label) =>
    tester.widget<DsButton>(find.widgetWithText(DsButton, label));

/// [time] as the English Material localizations show it (12-hour clock).
String _clockTime(DateTime time) {
  final local = time.toLocal();
  final minute = local.minute.toString().padLeft(2, '0');
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}
