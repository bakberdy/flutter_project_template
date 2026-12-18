import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/shell/client_main_navigation_bar.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];

Future<ClientAppLocalizations> _l10n(Locale locale) =>
    ClientAppLocalizations.delegate.load(locale);

/// The operations a protected tab loads from; none runs for a guest.
const _tabOps = <String>[
  FakeNotificationRemoteDataSource.listOp,
  FakeNotificationRemoteDataSource.unreadCountOp,
  SampleOwnProfileRemoteDataSource.getOp,
];

Map<String, int> _counts() => {
  for (final op in _tabOps) op: FakeCallControl.instance.calls(op),
};

/// A protected tab: the route the shell shows, the wall copy for a guest and
/// what the bar item is called.
class _Tab {
  const _Tab(this.tab, this.route, this.label, this.wallTitle);

  final ClientMainTab tab;
  final String route;
  final String Function(ClientAppLocalizations) label;
  final Future<String> Function(Locale) wallTitle;
}

final _protectedTabs = <_Tab>[
  _Tab(
    ClientMainTab.notifications,
    'NotificationsTabRoute',
    (l) => l.mainNavigationNotifications,
    (locale) async => (await ClientNotificationsLocalizations.delegate.load(
      locale,
    )).notificationsWallTitle,
  ),
  _Tab(
    ClientMainTab.profile,
    'ProfileTabRoute',
    (l) => l.mainNavigationProfile,
    (locale) async => (await ClientProfileLocalizations.delegate.load(
      locale,
    )).profileWallTitle,
  ),
];

Finder _bar() => find.byType(ClientMainNavigationBar);

bool _selected(WidgetTester tester, String label) =>
    tester.widget<DsNavigationItem>(mainTabItem(label)).selected;

void main() {
  group('the three-item bar', () {
    for (final locale in _locales) {
      testWidgets('Home, Notifications, Profile in ${locale.languageCode}', (
        tester,
      ) async {
        final l10n = await _l10n(locale);
        await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
        );

        final labels = [
          l10n.mainNavigationHome,
          l10n.mainNavigationNotifications,
          l10n.mainNavigationProfile,
        ];
        final xs = [
          for (final label in labels)
            tester
                .getCenter(
                  find.descendant(of: _bar(), matching: find.text(label)),
                )
                .dx,
        ];
        expect(xs, orderedEquals([...xs]..sort()), reason: 'left to right');
        expect(xs.toSet(), hasLength(3));
        expect(mainTabItems, findsNWidgets(ClientMainTab.values.length));
        expect(createAction, findsNothing);
        expect(ClientMainTab.values, [
          ClientMainTab.home,
          ClientMainTab.notifications,
          ClientMainTab.profile,
        ]);
      });
    }

    testWidgets('Home is selected at the start', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      expect(app.routeChain, [
        'RootNavigationRoute',
        'MainNavigationRoute',
        'HomeTabRoute',
      ]);
      expect(_selected(tester, l10n.mainNavigationHome), isTrue);
      expect(_selected(tester, l10n.mainNavigationNotifications), isFalse);
      expect(_selected(tester, l10n.mainNavigationProfile), isFalse);
    });
  });

  group('a guest', () {
    for (final tab in _protectedTabs) {
      testWidgets('${tab.tab.name}: the wall shows and no request is sent', (
        tester,
      ) async {
        final l10n = await _l10n(const Locale('en'));
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );
        final before = _counts();

        await tapMainTab(tester, tab.label(l10n));

        expect(app.shows(tab.route), isTrue);
        expect(
          find.text(await tab.wallTitle(const Locale('en'))),
          findsOneWidget,
        );
        expect(_counts(), before, reason: 'a guest loads nothing');
        expect(_selected(tester, tab.label(l10n)), isTrue);
      });
    }
  });

  group('a signed-in user', () {
    for (final tab in _protectedTabs) {
      testWidgets('${tab.tab.name}: the tab opens with no wall', (
        tester,
      ) async {
        final l10n = await _l10n(const Locale('en'));
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: const ClientViewer.signedIn(),
        );

        await tapMainTab(tester, tab.label(l10n));

        expect(app.shows(tab.route), isTrue);
        expect(
          find.text(await tab.wallTitle(const Locale('en'))),
          findsNothing,
        );
        expect(_selected(tester, tab.label(l10n)), isTrue);
        expect(_selected(tester, l10n.mainNavigationHome), isFalse);
      });
    }

    testWidgets('switching tabs and back keeps one tab selected', (
      tester,
    ) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );

      await tapMainTab(tester, l10n.mainNavigationProfile);
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await tapMainTab(tester, l10n.mainNavigationHome);

      expect(app.shows('HomeTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationHome), isTrue);
      expect(_selected(tester, l10n.mainNavigationNotifications), isFalse);
      expect(_selected(tester, l10n.mainNavigationProfile), isFalse);
    });
  });
}
