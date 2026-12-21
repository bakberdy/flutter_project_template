// What the UI matrix tests of this module share: the routes as the client
// app mounts them (at the root of the test router), the environment with
// the identity providers set, and finders for the fields of the flows.
// Nothing here is a fake: the fakes live in `client_test_support`.
import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

final PageInfo _hostPage = PageInfo(
  'TestHostRoute',
  builder: (_) => const Scaffold(body: SizedBox.expand()),
);

/// The sign-in, registration, phone-verification and risk-acknowledgment
/// routes at the root of the router, as `ClientAppRouter` mounts them (the
/// sign-in and the registration at the root, the other two over the whole
/// app).
final List<AutoRoute> authUiRoutes = [
  // The page the flows that the app pushes over its shell are pushed over:
  // it has a Scaffold, so a Snackbar shown as a flow closes stays visible.
  AutoRoute(page: _hostPage, path: hostPath),
  AutoRoute(
    page: AuthWrapperRoute.page,
    path: signInPath,
    children: [
      AutoRoute(page: AuthPhoneRoute.page, path: 'phone', initial: true),
      AutoRoute(page: AuthCodeRoute.page, path: 'code'),
    ],
  ),
  AutoRoute(
    page: RegistrationRoute.page,
    path: registrationPath,
    children: registrationRoutes,
  ),
  ...clientAuthPhoneVerificationRoutes,
];

const String hostPath = '/host';

/// The flows sit at paths of the test router that are not the app's own:
/// the harness answers `ClientAuthPaths.signIn` and `signUp` as gates (it
/// records them and blocks them), as the pushes of a flow under test.
const String signInPath = '/test-sign-in';
const String registrationPath = '/test-sign-up';
const String phoneVerificationPath = ClientAuthPaths.phoneVerification;

/// A number as a person types it into the phone field (10 national digits).
const String phoneDigits = '2025550143';

/// The number of [phoneDigits] as the sample data sees it.
const String phoneE164 = '+1$phoneDigits';

/// When a suspension ends and when a deletion runs out.
final DateTime suspendedUntil = DateTime.utc(2026, 12, 31, 12);
final DateTime deletionDue = DateTime.utc(2026, 12, 25);

/// Starts the environment. Signed out by default; [apple] and [google] decide
/// which provider buttons the platform offers.
Future<ClientFakeEnvironment> createAuthEnvironment({
  ClientViewer viewer = ClientViewer.guest,
  bool apple = false,
  bool google = false,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  // The fakes read "now" from the clock the widgets run on: the timed
  // pumps move it (resend countdown, code expiry, limits).
  sl<ClientViewerSession>().now = () => clock.now();
  sl<SampleAppleIdentityProvider>().available = apple;
  sl<SampleGoogleIdentityProvider>().available = google;
  return env;
}

Future<ClientAuthLocalizations> l10nOf(Locale locale) =>
    ClientAuthLocalizations.delegate.load(locale);

/// The text field of the phone input.
Finder phoneInput() => find.descendant(
  of: find.byType(DsPhoneField),
  matching: find.byType(EditableText),
);

/// The code field of the OTP input.
Finder codeInput() => find.descendant(
  of: find.byType(DsOtpInput),
  matching: find.byType(EditableText),
);

/// The button with [label] (exactly one).
Finder buttonLabelled(String label) => find.widgetWithText(DsButton, label);

Future<void> typeInto(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(field, text);
  await tester.pump();
}

/// Taps and lets the timed pumps run (never `pumpAndSettle`).
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  // The screens scroll: a button below the fold is scrolled into view, as
  // the person does.
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settleClient(tester);
}

/// How many times the flow told the shell that a sign-in or registration
/// completed (`NavigationController.authenticated`), after which the root
/// resolver drops the flow.
int authenticatedCommands(ClientTestRouter shell) =>
    shell.navigation.sent.whereType<AuthenticatedCommand>().length;

/// How many times the flow asked the shell to read the user again (a
/// verified phone, a confirmed link).
int refreshUserCommands(ClientTestRouter shell) =>
    shell.navigation.sent.whereType<RefreshUserCommand>().length;

/// The back (or close) button of the app bar, found by its screen-reader
/// label in [locale].
Future<Finder> appBarBackButton(Locale locale) async {
  final label = (await DesignSystemLocalizations.delegate.load(locale))
      .appBarBack;
  return find.byWidgetPredicate(
    (widget) => widget is DsIconButton && widget.semanticLabel == label,
  );
}

/// A registration token of a new identity, held for the registration to
/// redeem: the sample accounts issue it, so the registration accepts it.
void holdRegistrationToken() => sl<RegistrationTokenRepository>().hold(
  RegistrationToken(
    value: sl<SampleAccounts>().issueToken(phone: phoneE164),
    expiresAt: clock.now().add(const Duration(minutes: 30)),
  ),
);

/// A Snackbar must not hide the primary action of the screen it reports
/// on: the person has to be able to try again at once. Fails when a
/// Snackbar on the screen overlaps [button].
void expectSnackbarClearOf(WidgetTester tester, Finder button) {
  final snackbars = find.byType(SnackBar);
  expect(snackbars, findsOneWidget, reason: 'the Snackbar is on the screen');
  final snackbar = tester.getRect(snackbars);
  final action = tester.getRect(button);
  expect(
    snackbar.overlaps(action),
    isFalse,
    reason: 'the Snackbar $snackbar covers the button $action',
  );
}
