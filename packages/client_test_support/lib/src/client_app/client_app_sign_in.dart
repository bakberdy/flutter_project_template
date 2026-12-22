import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_auth/fake_browser_authorization_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// Signs in the way a person does, through the real auth flow of the app
/// that is already open (a sign-in wall or ⊕ opened it): presses "Sign in",
/// and the fake browser comes back with [account].
Future<void> signInThroughTheApp(
  WidgetTester tester, {
  ClientViewer account = const ClientViewer.signedIn(),
}) async {
  sl<FakeBrowserAuthorizationDataSource>().onSignedIn = () =>
      sl<ClientViewerSession>().viewer = account;
  final locale = Localizations.localeOf(
    tester.element(find.byType(Navigator).last),
  );
  final l10n = await ClientAuthLocalizations.delegate.load(locale);
  await tapVisible(
    tester,
    find.widgetWithText(DsButton, l10n.authBrowserSignIn),
  );
  await settleApp(tester, seconds: 3);
}

/// Signs the user out the way the account screens do: asks the app's
/// `NavigationBloc` for the logout, which the real `App` turns into the
/// session end (pending intent cleared, tokens cleared, guest shell).
Future<void> signOutThroughTheApp(WidgetTester tester) async {
  final context = tester.element(find.byType(Navigator).first);
  context.read<NavigationBloc>().add(const NavigationEvent.loggedOut());
  await settleApp(tester, seconds: 3);
}
