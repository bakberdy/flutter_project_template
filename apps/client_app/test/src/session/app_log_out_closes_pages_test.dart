import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/register_app_objects.dart';

const _logOut = SampleUserRemoteDataSource.logOutOp;

/// The sample devices as the devices page names them; the first is this one.
const _devices = ['iPhone · iOS', 'Tablet · Android', 'Android'];

late ClientProfileLocalizations _l10n;

BuildContext _context(WidgetTester tester) =>
    tester.element(find.byType(Navigator).first);

User? _user(WidgetTester tester) =>
    _context(tester).read<UserBloc>().state.user;

Future<ClientAppHandle> _pumpSignedIn(WidgetTester tester) => pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerAppObjects,
  viewer: const ClientViewer.signedIn(),
);

Future<ClientAppHandle> _openDevices(WidgetTester tester) async {
  final app = await _pumpSignedIn(tester);
  await app.open(ClientProfilePaths.devices);
  _expectDevicesOpen(tester, app, _devices);
  return app;
}

/// Swipes the row of [device], ends its session and confirms with [confirm].
Future<void> _endSession(
  WidgetTester tester, {
  required String device,
  required String confirm,
}) async {
  await tester.drag(find.text(device), const Offset(-300, 0));
  await settleApp(tester);
  await tester.tap(find.text(_l10n.revokeSession).first);
  await settleApp(tester);
  await tapAlertAction(tester, confirm);
}

Future<void> _signOutThisDevice(WidgetTester tester) => _endSession(
  tester,
  device: _devices.first,
  confirm: _l10n.accountSignOut,
);

/// The page is on top, lists exactly [devices] and the person is signed in.
void _expectDevicesOpen(
  WidgetTester tester,
  ClientAppHandle app,
  List<String> devices,
) {
  expect(_user(tester), isNotNull);
  expect(app.rootStack, [RootNavigationRoute.name, SessionsRoute.name]);
  for (final device in _devices) {
    expect(
      find.text(device),
      devices.contains(device) ? findsOneWidget : findsNothing,
      reason: device,
    );
  }
}

void _expectNoDevices() {
  expect(find.text(_l10n.sessionsTitle), findsNothing);
  for (final device in _devices) {
    expect(find.text(device), findsNothing, reason: device);
  }
}

/// A guest on the shell with nothing above it.
void _expectGuestOnShell(WidgetTester tester, ClientAppHandle app) {
  expect(_user(tester), isNull);
  expect(app.rootStack, [RootNavigationRoute.name]);
  expect(app.shows('HomeTabRoute'), isTrue);
  _expectNoDevices();
}

/// What the API layer does when the server refuses the session of an account
/// that is pending deletion: the tokens go and the app is told the due date.
Future<void> _reportPendingDeletion(WidgetTester tester) async {
  sl<ClientViewerSession>().viewer = ClientViewer.guest;
  await tester.runAsync(() => sl<TokenStorage>().clearTokens());
  _context(tester).read<SessionBloc>().add(
    SessionEvent.accountStateReported(
      report: AccountDeletionPendingReport(dueOn: DateTime(2027)),
      userShown: true,
      userLoading: false,
    ),
  );
  await settleApp(tester);
}

/// Nothing of the person who signed out stays above the shell, on whatever
/// page the log-out began and whatever they opened while it ran. What opened
/// for the guest in the meantime stays.
void main() {
  setUpAll(() async {
    _l10n = await ClientProfileLocalizations.delegate.load(const Locale('en'));
  });

  group('this device signed out on the devices page', () {
    testWidgets('the page closes and the guest sees none of the devices', (
      tester,
    ) async {
      final app = await _openDevices(tester);

      await _signOutThisDevice(tester);

      _expectGuestOnShell(tester, app);
    });

    testWidgets('the same when the log-out request fails', (tester) async {
      final app = await _openDevices(tester);
      FakeCallControl.instance.failNextOffline(_logOut);

      await _signOutThisDevice(tester);

      expect(FakeCallControl.instance.calls(_logOut), 1);
      _expectGuestOnShell(tester, app);
      expect(
        await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
        isFalse,
      );
    });

    testWidgets('a refusal of the server keeps the page and the person', (
      tester,
    ) async {
      final app = await _openDevices(tester);
      FakeCallControl.instance.failNext(
        SampleSessionsRemoteDataSource.revokeOp,
      );

      await _signOutThisDevice(tester);

      expect(FakeCallControl.instance.calls(_logOut), 0);
      _expectDevicesOpen(tester, app, _devices);
    });
  });

  testWidgets('another device signed out keeps the page open', (tester) async {
    final app = await _openDevices(tester);

    await _endSession(
      tester,
      device: 'Tablet · Android',
      confirm: _l10n.revokeSession,
    );

    expect(FakeCallControl.instance.calls(_logOut), 0);
    _expectDevicesOpen(tester, app, ['iPhone · iOS', 'Android']);
  });

  group('a log-out', () {
    testWidgets('closes every page above the shell, whatever its module', (
      tester,
    ) async {
      final app = await _openDevices(tester);
      await app.open(ClientNotificationsPaths.settings);
      expect(app.rootStack, hasLength(3));

      await signOutThroughTheApp(tester);

      _expectGuestOnShell(tester, app);
    });

    testWidgets('closes the page inside the Profile tab, also for the next '
        'person', (tester) async {
      final appL10n = await ClientAppLocalizations.delegate.load(
        const Locale('en'),
      );
      final app = await _pumpSignedIn(tester);
      await tapMainTab(tester, appL10n.mainNavigationProfile);
      await tapVisible(tester, find.text(_l10n.accountEditProfile));
      expect(app.routeChain.last, ProfileEditorRoute.name);
      await app.open(ClientProfilePaths.devices);

      await _signOutThisDevice(tester);

      _expectGuestOnShell(tester, app);
      await app.open(ClientAuthPaths.signIn);
      await signInThroughTheApp(
        tester,
        account: const ClientViewer.signedIn(userId: 'user-2'),
      );
      await tapMainTab(tester, appL10n.mainNavigationProfile);
      expect(_user(tester)?.id, 'user-2');
      expect(app.routeChain.last, UserProfileRoute.name);
    });

    testWidgets('closes a page that was opened while it ran', (tester) async {
      final app = await _pumpSignedIn(tester);
      FakeCallControl.instance.hold(_logOut);
      await signOutThroughTheApp(tester);
      await app.open(ClientProfilePaths.devices);
      _expectDevicesOpen(tester, app, _devices);

      FakeCallControl.instance.release(_logOut);
      await settleApp(tester);

      _expectGuestOnShell(tester, app);
    });

    testWidgets('closes a page that is not on screen yet when it ends', (
      tester,
    ) async {
      final app = await _pumpSignedIn(tester);
      FakeCallControl.instance.hold(_logOut);
      await signOutThroughTheApp(tester);
      app.router.pushPath<void>(ClientProfilePaths.devices).ignore();
      // The guard lets the page open; no frame shows it.
      await tester.binding.delayed(const Duration(milliseconds: 1));
      expect(app.rootStack.last, SessionsRoute.name);

      FakeCallControl.instance.release(_logOut);
      for (var turn = 0; turn < 100 && _user(tester) != null; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2)),
        );
        await tester.binding.delayed(Duration.zero);
      }
      await settleApp(tester);

      _expectGuestOnShell(tester, app);
    });

    testWidgets('closes the prompt of a session that ended while it ran', (
      tester,
    ) async {
      final app = await _pumpSignedIn(tester);
      FakeCallControl.instance.hold(_logOut);
      await signOutThroughTheApp(tester);
      await endSessionThroughTheApp(tester);
      expect(find.text(_l10n.sessionExpiredTitle), findsOneWidget);

      FakeCallControl.instance.release(_logOut);
      await settleApp(tester);

      _expectGuestOnShell(tester, app);
      expect(find.text(_l10n.sessionExpiredTitle), findsNothing);
    });

    testWidgets('keeps the sign-in the person opened while it ran, without '
        'the pages around it', (tester) async {
      final app = await _openDevices(tester);
      FakeCallControl.instance.hold(_logOut);
      await signOutThroughTheApp(tester);
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, _l10n.sessionExpiredSignIn);
      await app.open(ClientNotificationsPaths.settings);
      expect(app.rootStack, [
        RootNavigationRoute.name,
        SessionsRoute.name,
        AuthWrapperRoute.name,
        NotificationSettingsRoute.name,
      ]);

      FakeCallControl.instance.release(_logOut);
      await settleApp(tester);

      expect(app.rootStack, [RootNavigationRoute.name, AuthWrapperRoute.name]);

      await tester.binding.handlePopRoute();
      await settleApp(tester);

      _expectGuestOnShell(tester, app);
    });

    testWidgets('keeps the deletion notice that opened while it ran, without '
        'the page below', (tester) async {
      final app = await _openDevices(tester);
      FakeCallControl.instance.hold(_logOut);
      await signOutThroughTheApp(tester);
      await _reportPendingDeletion(tester);
      expect(app.rootStack.last, DeletionNoticeRoute.name);

      FakeCallControl.instance.release(_logOut);
      await settleApp(tester);

      expect(app.rootStack, [
        RootNavigationRoute.name,
        DeletionNoticeRoute.name,
      ]);

      await tapVisible(tester, find.text(_l10n.userDeletionBackToApp));

      _expectGuestOnShell(tester, app);
    });

    testWidgets('closes nothing once the app went away', (tester) async {
      await _openDevices(tester);
      FakeCallControl.instance.hold(_logOut);
      await signOutThroughTheApp(tester);

      await tester.pumpWidget(const SizedBox());
      FakeCallControl.instance.release(_logOut);
      await settleApp(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
