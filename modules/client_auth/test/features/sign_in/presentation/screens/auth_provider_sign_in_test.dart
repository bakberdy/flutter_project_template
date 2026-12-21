import 'package:client_auth/src/common/domain/entities/apple_credential.dart';
import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/failures/account_deletion_pending_failure.dart';
import 'package:client_auth/src/common/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_phone/presentation/screens/auth_code_screen.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/package_assets.dart';
import '../../../../support/auth_harness.dart';

void main() {
  usePackageAssets();
  setUpAll(AuthHarness.setUpAll);

  late AuthHarness harness;

  setUp(() => harness = AuthHarness());
  tearDown(() => harness.dispose());

  const credential = AppleCredential(
    identityToken: 'apple-token',
    nonce: 'raw-nonce',
  );

  void offer({bool apple = true, bool google = true}) {
    when(() => harness.apple.isAvailable).thenReturn(Right(apple));
    when(() => harness.google.isAvailable).thenReturn(Right(google));
  }

  /// Not pumpAndSettle: the progress line and the snackbar keep animating.
  Future<void> tap(WidgetTester tester, Type button) async {
    await tester.tap(find.byType(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('iOS with a Google client id: Apple and Google', (tester) async {
    offer();
    await harness.pump(tester);

    expect(find.byType(DsAppleButton), findsOneWidget);
    expect(find.byType(DsGoogleButton), findsOneWidget);
    expect(find.text('or'), findsOneWidget);
  });

  testWidgets('Android: Google only', (tester) async {
    offer(apple: false);
    await harness.pump(tester);

    expect(find.byType(DsAppleButton), findsNothing);
    expect(find.byType(DsGoogleButton), findsOneWidget);
  });

  testWidgets('no provider offered: no buttons, no separator', (tester) async {
    offer(apple: false, google: false);
    await harness.pump(tester);

    expect(find.byType(DsAppleButton), findsNothing);
    expect(find.byType(DsGoogleButton), findsNothing);
    expect(find.text('or'), findsNothing);
  });

  testWidgets('a linked Apple identity signs in', (tester) async {
    offer();
    when(harness.apple.requestCredential)
        .thenAnswer((_) async => const Right(credential));
    when(() => harness.repository.signInWithApple(any())).thenAnswer(
      (_) async =>
          const Right(SignedIn(userId: 'user-1', consentRequired: false)),
    );
    await harness.pump(tester);

    await tap(tester, DsAppleButton);

    verify(() => harness.repository.signInWithApple(credential)).called(1);
    expect(
      harness.navigation.sent.firstOrNull,
      isA<AuthenticatedCommand>(),
    );
    expect(harness.openedPaths, isEmpty);
  });

  testWidgets('a pending deletion opens the deletion state, no Snackbar', (
    tester,
  ) async {
    offer();
    when(harness.apple.requestCredential)
        .thenAnswer((_) async => const Right(credential));
    when(() => harness.repository.signInWithApple(any())).thenAnswer(
      (_) async => Left(
        AccountDeletionPendingFailure(
          dueOn: DateTime(2026, 12, 27),
          source: 'test',
        ),
      ),
    );
    await harness.pump(tester);

    await tap(tester, DsAppleButton);

    expect(harness.openedPaths, [
      ClientProfilePaths.deletionNoticeDue(
        dueOn: DateTime(2026, 12, 27).toIso8601String(),
      ),
    ]);
    expect(find.byType(DsSnackbar), findsNothing);
  });

  testWidgets('a new Google identity opens the registration with its token', (
    tester,
  ) async {
    offer();
    final token = RegistrationToken(
      value: 'r' * 40,
      expiresAt: clock.now().add(const Duration(minutes: 30)),
    );
    when(harness.google.requestIdToken)
        .thenAnswer((_) async => const Right('google-token'));
    when(() => harness.repository.signInWithGoogle('google-token'))
        .thenAnswer((_) async => Right(RegistrationRequired(token: token)));
    await harness.pump(tester);

    await tap(tester, DsGoogleButton);

    expect(harness.openedPaths, [ClientAuthPaths.signUp]);
    expect(harness.registrationTokens.current, token);
    expect(harness.navigation.sent.firstOrNull, isNull);

    // Back from the registration the buttons work again.
    await tap(tester, DsGoogleButton);

    verify(() => harness.repository.signInWithGoogle('google-token')).called(2);
  });

  testWidgets('a cancelled sheet: Snackbar, stays, SMS still works', (
    tester,
  ) async {
    offer();
    when(harness.apple.requestCredential).thenAnswer(
      (_) async => const Left(
        ProviderSignInCancelledFailure(
          provider: IdentityProvider.apple,
          source: 'test',
        ),
      ),
    );
    when(() => harness.repository.requestSmsCode(any()))
        .thenAnswer((_) async => Right(smsCodeRequest(clock.now())));
    await harness.pump(tester);

    await tap(tester, DsAppleButton);

    expect(
      find.text(
        'Sign-in with Apple was cancelled. '
        'You can sign in with your phone number.',
      ),
      findsOneWidget,
    );
    verifyNever(() => harness.repository.signInWithApple(any()));
    expect(harness.navigation.sent.firstOrNull, isNull);

    await tester.enterText(
      find.descendant(
        of: find.byType(DsPhoneField),
        matching: find.byType(EditableText),
      ),
      '2025550143',
    );
    await tester.tap(find.widgetWithText(DsButton, 'Get code'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthCodeScreen), findsOneWidget);
  });

  testWidgets('an SDK failure shows a Snackbar and stays', (tester) async {
    offer();
    when(harness.google.requestIdToken).thenAnswer(
      (_) async => const Left(
        ProviderSdkFailure(provider: IdentityProvider.google, source: 'test'),
      ),
    );
    await harness.pump(tester);

    await tap(tester, DsGoogleButton);

    expect(
      find.text(
        'Could not sign in with Google. '
        'Try again or sign in with your phone number.',
      ),
      findsOneWidget,
    );
    expect(find.byType(DsGoogleButton), findsOneWidget);
  });

  testWidgets('PROVIDER_UNAVAILABLE: Snackbar, the buttons work again', (
    tester,
  ) async {
    offer();
    when(harness.google.requestIdToken)
        .thenAnswer((_) async => const Right('google-token'));
    when(() => harness.repository.signInWithGoogle(any())).thenAnswer(
      (_) async => const Left(
        ProviderUnavailableFailure(
          provider: IdentityProvider.google,
          source: 'test',
        ),
      ),
    );
    await harness.pump(tester);

    await tap(tester, DsGoogleButton);

    expect(
      find.text(
        'Sign-in with Google is unavailable right now. '
        'Sign in with your phone number.',
      ),
      findsOneWidget,
    );
    final google = tester.widget<DsGoogleButton>(
      find.byType(DsGoogleButton),
    );
    expect(google.onPressed, isNotNull);
  });

  testWidgets('PROVIDER_TOKEN_INVALID shows a Snackbar', (tester) async {
    offer();
    when(harness.apple.requestCredential)
        .thenAnswer((_) async => const Right(credential));
    when(() => harness.repository.signInWithApple(any())).thenAnswer(
      (_) async => const Left(
        ProviderTokenInvalidFailure(
          provider: IdentityProvider.apple,
          source: 'test',
        ),
      ),
    );
    await harness.pump(tester);

    await tap(tester, DsAppleButton);

    expect(
      find.text(
        'Could not confirm your Apple account. '
        'Try again or sign in with your phone number.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the buttons are disabled while a sign-in runs', (
    tester,
  ) async {
    offer();
    when(harness.apple.requestCredential).thenAnswer(
      (_) => Future<Either<Failure, AppleCredential>>.delayed(
        const Duration(seconds: 1),
        () => const Right(credential),
      ),
    );
    when(() => harness.repository.signInWithApple(any())).thenAnswer(
      (_) async =>
          const Right(SignedIn(userId: 'user-1', consentRequired: false)),
    );
    await harness.pump(tester);

    await tester.tap(find.byType(DsAppleButton));
    await tester.pump();

    expect(
      tester.widget<DsAppleButton>(find.byType(DsAppleButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<DsGoogleButton>(find.byType(DsGoogleButton)).onPressed,
      isNull,
    );
    expect(find.byType(DsProgress), findsNothing);
    expect(
      tester
          .widget<DsButton>(find.widgetWithText(DsButton, 'Get code'))
          .onPressed,
      isNull,
    );

    await tester.pump(const Duration(seconds: 1));
    verify(() => harness.repository.signInWithApple(any())).called(1);
  });
}
