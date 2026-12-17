import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/shell/client_main_navigation_bar.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];

Future<ClientAppLocalizations> _l10n(Locale locale) =>
    ClientAppLocalizations.delegate.load(locale);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

Future<ClientPlansLocalizations> _plansL10n(Locale locale) =>
    ClientPlansLocalizations.delegate.load(locale);

Future<ClientNotificationsLocalizations> _notificationsL10n(Locale locale) =>
    ClientNotificationsLocalizations.delegate.load(locale);

Future<ClientProfileLocalizations> _profileL10n(Locale locale) =>
    ClientProfileLocalizations.delegate.load(locale);

/// The operations a protected tab loads from; none runs for a guest.
const _tabOps = <String>[
  FakePlansRemoteDataSource.listOp,
  FakeSavedEventsRemoteDataSource.listOp,
  FakeNotificationRemoteDataSource.listOp,
  FakeNotificationRemoteDataSource.unreadCountOp,
  FakeOwnProfileRemoteDataSource.getOp,
  FakeChatRemoteDataSource.getBadgeOp,
];

Map<String, int> _counts() => {
  for (final op in _tabOps) op: FakeCallControl.instance.calls(op),
};

/// A protected tab: the route the shell shows, the wall copy for a guest
/// and what the bar item is called (BRQ-01 R18, S11, AC21).
class _Tab {
  const _Tab(this.tab, this.route, this.label, this.wallTitle);

  final ClientMainTab tab;
  final String route;
  final String Function(ClientAppLocalizations) label;
  final Future<String> Function(Locale) wallTitle;
}

final _protectedTabs = <_Tab>[
  _Tab(
    ClientMainTab.myEvents,
    'MyEventsTabRoute',
    (l) => l.mainNavigationMyEvents,
    (locale) async => (await _plansL10n(locale)).myEventsWallTitle,
  ),
  _Tab(
    ClientMainTab.notifications,
    'NotificationsTabRoute',
    (l) => l.mainNavigationNotifications,
    (locale) async => (await _notificationsL10n(locale)).notificationsWallTitle,
  ),
  _Tab(
    ClientMainTab.profile,
    'ProfileTabRoute',
    (l) => l.mainNavigationProfile,
    (locale) async => (await _profileL10n(locale)).profileWallTitle,
  ),
];

Finder _bar() => find.byType(ClientMainNavigationBar);

void main() {
  group('the five-item bar (BRQ-01 R18)', () {
    for (final locale in _locales) {
      testWidgets('Feed, My events, create, Notifications, Profile in '
          '${locale.languageCode}', (tester) async {
        final l10n = await _l10n(locale);
        await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
        );

        final labels = [
          l10n.mainNavigationFeed,
          l10n.mainNavigationMyEvents,
          l10n.mainNavigationCreate,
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
        expect(xs.toSet(), hasLength(5));

        // Four tabs; ⊕ is an action beside them, not a tab (R18).
        expect(mainTabItems, findsNWidgets(ClientMainTab.values.length));
        expect(createAction, findsOneWidget);
        expect(ClientMainTab.values, [
          ClientMainTab.feed,
          ClientMainTab.myEvents,
          ClientMainTab.notifications,
          ClientMainTab.profile,
        ]);
        // There is no Chats tab (R18).
        expect(
          find.descendant(of: _bar(), matching: find.text('Chats')),
          findsNothing,
        );
      });
    }

    testWidgets('the Feed is selected at the start', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      expect(app.routeChain, [
        'RootNavigationRoute',
        'MainNavigationRoute',
        'FeedTabRoute',
      ]);
      final feed = tester.widget<DsNavigationItem>(
        mainTabItem(
          (await _l10n(const Locale('en'))).mainNavigationFeed,
        ),
      );
      expect(feed.selected, isTrue);
    });

    testWidgets('tapping the active tab keeps it (reselection scrolls to the '
        'top, no navigation)', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await tapMainTab(tester, l10n.mainNavigationFeed);

      expect(app.routeChain, [
        'RootNavigationRoute',
        'MainNavigationRoute',
        'FeedTabRoute',
      ]);
    });
  });

  group('what each protected tab shows a guest (BRQ-01 S11, R17, AC21)', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final tab in _protectedTabs) {
        testWidgets('${tab.tab.name} is the registration wall in '
            '${locale.languageCode}, the bar stays and nothing is requested', (
          tester,
        ) async {
          final l10n = await _l10n(locale);
          final app = await pumpClientApp(
            tester,
            app: const App(),
            registerApp: registerSessionObjects,
            locale: locale,
          );
          final before = _counts();
          final totalBefore = FakeCallControl.instance.totalCalls;

          await tapMainTab(tester, tab.label(l10n));

          expect(
            app.routeChain,
            containsAllInOrder(['MainNavigationRoute', tab.route]),
          );
          expect(find.text(await tab.wallTitle(locale)), findsOneWidget);
          expect(
            find.text((await _sharedL10n(locale)).registrationWallRegister),
            findsOneWidget,
          );
          expect(
            find.text((await _sharedL10n(locale)).registrationWallSignIn),
            findsOneWidget,
          );
          expect(_bar(), findsOneWidget, reason: 'the bar stays (AC21)');
          expect(_counts(), before, reason: 'R17: no data of the tab');
          expect(
            FakeCallControl.instance.totalCalls,
            totalBefore,
            reason: 'R17: no operation of any kind',
          );
          expect(app.environment.apiRequestsWithoutFake, isEmpty);
        });
      }

      testWidgets('the Feed is never a wall in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          locale: locale,
        );

        for (final tab in _protectedTabs) {
          expect(find.text(await tab.wallTitle(locale)), findsNothing);
        }
        expect(
          find.text((await _sharedL10n(locale)).registrationWallRegister),
          findsNothing,
        );
      });
    }

    for (final tab in _protectedTabs) {
      testWidgets('${tab.tab.name} wall: Register and Sign in open the '
          'sign-in flow with the tab pending', (tester) async {
        final l10n = await _l10n(const Locale('en'));
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );
        await tapMainTab(tester, tab.label(l10n));

        await tapVisible(
          tester,
          find.text((await _sharedL10n()).registrationWallRegister),
        );
        expect(app.shows(AuthWrapperRoute.name), isTrue);
        expect(await _pending(tester), PendingDestination.tab(tab.tab));

        // Back from the flow returns to the same wall, nothing is lost.
        await tester.binding.handlePopRoute();
        await settleApp(tester);
        expect(app.shows(tab.route), isTrue);
        expect(
          find.text(await tab.wallTitle(const Locale('en'))),
          findsOneWidget,
        );

        await tapVisible(
          tester,
          find.text((await _sharedL10n()).registrationWallSignIn),
        );
        expect(app.shows(AuthWrapperRoute.name), isTrue);
        expect(await _pending(tester), PendingDestination.tab(tab.tab));
      });
    }
  });

  group('what each protected tab shows a signed-in user', () {
    final viewers = <ClientViewer>[
      const ClientViewer.signedIn(),
      const ClientViewer.signedIn(phoneVerified: false),
      const ClientViewer.signedIn(
        participantRiskAcknowledged: false,
        organizerRiskAcknowledged: false,
      ),
    ];
    for (final viewer in viewers) {
      for (final tab in _protectedTabs) {
        testWidgets('${viewer.label}: ${tab.tab.name} is the tab itself, no '
            'wall', (tester) async {
          final l10n = await _l10n(const Locale('en'));
          final app = await pumpClientApp(
            tester,
            app: const App(),
            registerApp: registerSessionObjects,
            viewer: viewer,
          );

          await tapMainTab(tester, tab.label(l10n));

          expect(app.shows(tab.route), isTrue);
          expect(
            find.text(await tab.wallTitle(const Locale('en'))),
            findsNothing,
          );
          expect(
            find.text((await _sharedL10n()).registrationWallRegister),
            findsNothing,
          );
          expect(_bar(), findsOneWidget);
          final item = tester.widget<DsNavigationItem>(
            mainTabItem(tab.label(l10n)),
          );
          expect(item.selected, isTrue);
        });
      }
    }
  });

  group('the create action ⊕ (BRQ-01 A27, AC22)', () {
    testWidgets('a guest meets sign-in with create_event pending, not the '
        'form', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await tapCreate(tester);

      expect(app.shows(AuthWrapperRoute.name), isTrue);
      expect(app.shows(EventEditorRoute.name), isFalse);
      expect(
        await _pending(tester),
        const PendingAction(type: PendingAction.createEventType),
      );
      expect(
        FakeCallControl.instance.calls(
          FakeEventPublishRemoteDataSource.createOp,
        ),
        0,
        reason: 'nothing is created',
      );
    });

    testWidgets('abandoning the sign-in creates nothing and returns to the '
        'Feed', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapCreate(tester);

      await tester.binding.handlePopRoute();
      await settleApp(tester);

      expect(app.shows('FeedTabRoute'), isTrue);
      expect(app.shows(EventEditorRoute.name), isFalse);
      expect(
        FakeCallControl.instance.calls(
          FakeEventPublishRemoteDataSource.createOp,
        ),
        0,
      );
    });

    final signedIn = <ClientViewer>[
      const ClientViewer.signedIn(),
      const ClientViewer.signedIn(phoneVerified: false),
      const ClientViewer.signedIn(participantRiskAcknowledged: false),
      const ClientViewer.signedIn(organizerRiskAcknowledged: false),
    ];
    for (final viewer in signedIn) {
      testWidgets('${viewer.label} opens the empty form: the checks come at '
          'the first publication (BRQ-01 R6)', (tester) async {
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: viewer,
        );

        await tapCreate(tester);

        expect(app.shows(EventEditorRoute.name), isTrue);
        expect(app.shows(AuthWrapperRoute.name), isFalse);
        expect(app.shows(PhoneVerificationWrapperRoute.name), isFalse);
        expect(app.shows(RiskAcknowledgmentRoute.name), isFalse);
      });
    }
  });

  group('badges (BRQ-10, BRQ-09)', () {
    testWidgets('the Notifications tab shows the unread count', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
        seed: (_) async {
          sl<FakeNotificationRemoteDataSource>()
            ..add(id: 'n-1')
            ..add(id: 'n-2')
            ..add(id: 'n-3', isRead: true);
        },
      );

      expect(
        find.descendant(
          of: mainTabItem(l10n.mainNavigationNotifications),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('no badge when nothing is unread', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );

      expect(
        find.descendant(
          of: mainTabItem(l10n.mainNavigationNotifications),
          matching: find.byType(DsBadge),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: mainTabItem(l10n.mainNavigationMyEvents),
          matching: find.byType(DsBadge),
        ),
        findsNothing,
      );
    });

    testWidgets('My events shows the unread chat messages', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
        seed: (_) async {
          sl<FakeChatWorld>()
            ..seedChat()
            ..addMessage('e-1', 'Hello')
            ..addMessage('e-1', 'Anyone there?');
        },
      );

      expect(
        find.descendant(
          of: mainTabItem(l10n.mainNavigationMyEvents),
          matching: find.byType(DsBadge),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a guest has no badge and no badge request', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      expect(find.byType(DsBadge), findsNothing);
      expect(l10n.mainNavigationNotifications, isNotEmpty);
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationRemoteDataSource.unreadCountOp,
        ),
        0,
      );
      expect(
        FakeCallControl.instance.calls(FakeChatRemoteDataSource.getBadgeOp),
        0,
      );
    });
  });

  group('the bottom bar on pushed pages', () {
    testWidgets('a page pushed over the shell covers it, Back returns the bar '
        'on the same tab', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationMyEvents);
      expect(_bar(), findsOneWidget);

      await app.open(ClientEventsPaths.eventPageOf('e-1'));
      expect(app.shows(EventPageRoute.name), isTrue);
      expect(_bar(), findsNothing);

      await tester.binding.handlePopRoute();
      await settleApp(tester);
      expect(_bar(), findsOneWidget);
      expect(app.shows('MyEventsTabRoute'), isTrue);
    });

    testWidgets('a page inside the Profile tab without showBottomNav hides '
        'the bar until Back', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);
      expect(_bar(), findsOneWidget);

      unawaited(app.router.navigatePath('/home/profile/editor'));
      await settleApp(tester);
      expect(app.shows('ProfileEditorRoute'), isTrue);
      expect(_bar(), findsNothing);

      await tester.binding.handlePopRoute();
      await settleApp(tester);
      expect(_bar(), findsOneWidget);
    });
  });

  group('the tab after the user changes', () {
    testWidgets('signing out returns to the Feed (BRQ-01 S2)', (tester) async {
      final l10n = await _l10n(const Locale('en'));
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      expect(app.shows('NotificationsTabRoute'), isTrue);

      await signOutThroughTheApp(tester);

      expect(app.shows('FeedTabRoute'), isTrue);
      expect(app.shows('NotificationsTabRoute'), isFalse);
    });
  });
}

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(() => sl<PendingIntentStore>().peek());
  return either?.fold((_) => null, (intent) => intent);
}
