// A push that arrives or is tapped while the app is open, from the device side
// of push to what the person sees.

import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/register_app_objects.dart';

void main() {
  late ClientAppLocalizations l10n;

  Future<ClientAppHandle> pump(WidgetTester tester) async {
    l10n = await ClientAppLocalizations.delegate.load(const Locale('en'));
    return pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: const ClientViewer.signedIn(),
    );
  }

  Finder badge(int count) => find.descendant(
    of: mainTabItem(l10n.mainNavigationNotifications),
    matching: find.text('$count'),
  );

  testWidgets('a push that arrives updates the badge', (tester) async {
    final app = await pump(tester);
    expect(badge(3), findsOneWidget);

    // Two of the three new entries are unread.
    sl<SampleNotificationDataSource>().seed(3);
    sl<FakePushRepository>().receive();
    await app.settle();

    expect(badge(2), findsOneWidget);
  });

  testWidgets('a push that arrives reloads an open notification center', (
    tester,
  ) async {
    final app = await pump(tester);
    await tapMainTab(tester, l10n.mainNavigationNotifications);
    expect(find.text('New sign-in'), findsOneWidget);

    sl<SampleNotificationDataSource>().seed(3);
    sl<FakePushRepository>().receive();
    await app.settle();

    expect(find.text('Notification 1'), findsOneWidget);
    expect(find.text('New sign-in'), findsNothing);
  });

  testWidgets('a tapped push is read, and the badge says so', (tester) async {
    final app = await pump(tester);
    expect(badge(3), findsOneWidget);

    sl<FakePushRepository>().tap('sample-security');
    await app.settle();

    expect(badge(2), findsOneWidget);
  });
}
