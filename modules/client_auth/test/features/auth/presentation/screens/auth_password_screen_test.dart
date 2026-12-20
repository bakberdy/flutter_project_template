import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_deletion_pending_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_auth/src/features/auth/presentation/screens/auth_password_screen.dart';
import 'package:client_auth/src/features/auth/presentation/screens/auth_phone_screen.dart';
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

  const signedIn = SignedIn(userId: 'user-1', consentRequired: false);

  final usernameInput = find.descendant(
    of: find.byType(DsTextField),
    matching: find.byType(EditableText),
  );
  final passwordInput = find.descendant(
    of: find.byType(DsPasswordField),
    matching: find.byType(EditableText),
  );
  final signInButton = find.widgetWithText(DsButton, 'Sign in');

  void answer(Either<Failure, SignInOutcome> result) =>
      when(() => harness.passwordRepository.signIn(any()))
          .thenAnswer((_) async => result);

  Future<void> fill(
    WidgetTester tester, {
    String username = 'emilys',
    String password = 'emilyspass',
  }) async {
    await tester.enterText(usernameInput, username);
    await tester.enterText(passwordInput, password);
    await tester.pump();
  }

  /// Not pumpAndSettle: the progress line and the snackbar keep animating.
  Future<void> tapSignIn(WidgetTester tester) async {
    await tester.tap(signInButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('shows both fields and the button', (tester) async {
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(usernameInput, findsOneWidget);
    expect(passwordInput, findsOneWidget);
    expect(signInButton, findsOneWidget);
  });

  testWidgets('the phone step offers the password sign-in', (tester) async {
    await harness.pump(tester);

    await tester.tap(find.text('Sign in with password'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthPasswordScreen), findsOneWidget);
    expect(find.byType(AuthPhoneScreen), findsNothing);
  });

  testWidgets('a blank form: inline error, no request', (tester) async {
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    await tapSignIn(tester);

    expect(find.text('Wrong username or password'), findsOneWidget);
    verifyNever(() => harness.passwordRepository.signIn(any()));
  });

  testWidgets('a signed-in answer tells the app', (tester) async {
    answer(const Right(signedIn));
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    await fill(tester, username: ' emilys ');
    await tapSignIn(tester);

    verify(
      () => harness.passwordRepository.signIn(
        const PasswordCredentials(username: 'emilys', password: 'emilyspass'),
      ),
    ).called(1);
    expect(
      harness.navigation.state.nextCommand,
      isA<AuthenticatedNavigationCommand>(),
    );
  });

  testWidgets('wrong credentials: inline error, edited away', (tester) async {
    answer(const Left(InvalidCredentialsFailure(source: 'test')));
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    await fill(tester, password: 'wrong');
    await tapSignIn(tester);

    expect(find.text('Wrong username or password'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.enterText(passwordInput, 'wrong1');
    await tester.pump();
    expect(find.text('Wrong username or password'), findsNothing);
  });

  testWidgets('another failure: Snackbar, the form stays', (tester) async {
    answer(Left(backendFailure('SOMETHING_ELSE', statusCode: 500)));
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    await fill(tester);
    await tapSignIn(tester);

    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.text('Wrong username or password'), findsNothing);
    expect(signInButton, findsOneWidget);
  });

  testWidgets('a pending deletion opens the deletion state, no Snackbar', (
    tester,
  ) async {
    answer(
      Left(
        AccountDeletionPendingFailure(
          dueOn: DateTime.utc(2026, 12, 25),
          source: 'test',
        ),
      ),
    );
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    await fill(tester);
    await tapSignIn(tester);

    expect(find.byType(SnackBar), findsNothing);
    expect(harness.openedPaths, [
      ClientProfilePaths.deletionNoticeDue(
        dueOn: DateTime.utc(2026, 12, 25).toIso8601String(),
      ),
    ]);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);

    await expectAccessibilityGuidelines(tester);
  });

  testWidgets('200% text on 360 dp wide: no overflow, button reachable', (
    tester,
  ) async {
    await harness.pump(tester, routes: const [AuthPasswordRoute()]);
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    await tester.ensureVisible(signInButton);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(signInButton.hitTestable(), findsOneWidget);
  });
}
