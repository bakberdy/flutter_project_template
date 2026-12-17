// The rows of the Profile tab (BRQ-02 S1) in the real app: the settings,
// appearance, language, editor and devices pages open inside the Profile tab
// and Back returns to it; the notification settings and My requests open over
// the app.
import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ClientAppHandle> _openProfileTab(WidgetTester tester) async {
  final l10n = await ClientAppLocalizations.delegate.load(const Locale('en'));
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    viewer: const ClientViewer.signedIn(),
  );
  await tapMainTab(tester, l10n.mainNavigationProfile);
  expect(app.shows(UserProfileRoute.name), isTrue);
  return app;
}

/// Everything a person sets up is behind the Settings action on the cover.
Future<void> _openSettings(WidgetTester tester) async {
  await tapVisible(tester, find.bySemanticsLabel('Settings').first);
  await settleApp(tester);
}

void main() {
  const inTheTab = <String, String>{
    'Appearance': UserPreferencesAppearanceRoute.name,
    'Language': UserPreferencesLocaleRoute.name,
  };
  for (final MapEntry(key: row, value: route) in inTheTab.entries) {
    testWidgets('$row opens inside the Profile tab and Back returns', (
      tester,
    ) async {
      final app = await _openProfileTab(tester);
      await _openSettings(tester);

      await tapVisible(tester, find.text(row));
      await settleApp(tester);

      expect(app.routeChain, contains('ProfileTabRoute'));
      expect(app.routeChain.last, route);

      await tester.binding.handlePopRoute();
      await settleApp(tester);
      expect(app.routeChain.last, SettingsRoute.name);
      expect(app.routeChain, contains('ProfileTabRoute'));
    });
  }

  testWidgets('Devices opens over the tab and Back returns to Settings', (
    tester,
  ) async {
    final app = await _openProfileTab(tester);
    await _openSettings(tester);

    await tapVisible(tester, find.text('Devices'));
    await settleApp(tester);
    expect(app.routeChain.last, SessionsRoute.name);
    expect(app.routeChain, isNot(contains('ProfileTabRoute')));
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, SettingsRoute.name);
  });

  testWidgets('Edit and Settings open inside the Profile tab', (tester) async {
    final app = await _openProfileTab(tester);

    await tester.tap(find.text('Edit'));
    await settleApp(tester);
    expect(app.routeChain, contains('ProfileTabRoute'));
    expect(app.routeChain.last, ProfileEditorRoute.name);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, UserProfileRoute.name);

    await tester.tap(find.bySemanticsLabel('Settings').first);
    await settleApp(tester);
    expect(app.routeChain, contains('ProfileTabRoute'));
    expect(app.routeChain.last, SettingsRoute.name);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, UserProfileRoute.name);
  });

  testWidgets('My requests and the notification settings open over the '
      'tab and Back returns', (tester) async {
    final app = await _openProfileTab(tester);

    await tapVisible(tester, find.text('My requests'));
    await settleApp(tester);
    expect(app.routeChain.last, MyRequestsRoute.name);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, UserProfileRoute.name);

    await _openSettings(tester);
    await tapVisible(tester, find.text('Notifications and sounds'));
    await settleApp(tester);
    expect(app.routeChain.last, isNot(SettingsRoute.name));
    expect(app.routeChain, isNot(contains('ProfileTabRoute')));
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(app.routeChain.last, SettingsRoute.name);
  });
}
