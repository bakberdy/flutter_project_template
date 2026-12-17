import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/app_registration.dart';
import '../../support/route_stack.dart';

/// The sign-in behaviour of the real app, told only by what a person sees and
/// by the route stacks, so it holds however the app opens the flow
/// (`protected-behaviour.md` of the client app cleanup: B4-B8, B13, G1-G4).
const _en = Locale('en');
const _suspended = ClientViewer.suspended(
  reason: 'Spam',
  appealCaseId: 'case-1',
);

Future<ClientAppLocalizations> _l10n() =>
    ClientAppLocalizations.delegate.load(_en);

Future<ClientAuthLocalizations> _authL10n() =>
    ClientAuthLocalizations.delegate.load(_en);

Future<ClientEventsLocalizations> _eventsL10n() =>
    ClientEventsLocalizations.delegate.load(_en);

Future<ClientProfileLocalizations> _profileL10n() =>
    ClientProfileLocalizations.delegate.load(_en);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

Future<ClientNotificationsLocalizations> _notificationsL10n([
  Locale locale = const Locale('en'),
]) => ClientNotificationsLocalizations.delegate.load(locale);

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(() => sl<PendingIntentStore>().peek());
  return either?.fold((_) => null, (intent) => intent);
}

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is DsButton && widget.label == label,
  description: 'DsButton "$label"',
);

bool _selected(WidgetTester tester, String tab) =>
    tester.widget<DsNavigationItem>(mainTabItem(tab)).selected;

/// Two taps with no frame in between: a double tap of a person.
Future<void> _tapTwice(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.tapAt(at);
  await settleApp(tester, seconds: 3);
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleApp(tester);
}

void _expectSignInShown(ClientAppHandle app) {
  expectRouteShown(app.router, AuthWrapperRoute.name);
  expect(find.byType(DsPhoneField), findsOneWidget);
}

void _expectNoFlow(ClientAppHandle app) {
  expectRouteGone(app.router, AuthWrapperRoute.name);
  expectRouteGone(app.router, RegistrationRoute.name);
  expect(
    find.byType(DsPhoneField, skipOffstage: false),
    findsNothing,
    reason: 'no sign-in screen is left, not even a covered one',
  );
}

void _expectRegistrationShown(ClientAppHandle app) {
  expectRouteShown(app.router, RegistrationRoute.name);
  expectRouteGone(app.router, AuthWrapperRoute.name);
}

/// The guest Feed with no page, flow or dialog above it.
Future<void> _expectGuestFeed(WidgetTester tester, ClientAppHandle app) async {
  final l10n = await _l10n();
  _expectNoFlow(app);
  expect(app.rootStack, [RootNavigationRoute.name]);
  expect(app.shows('FeedTabRoute'), isTrue);
  expect(find.text(l10n.sessionExpiredTitle), findsNothing);
  await tapMainTab(tester, l10n.mainNavigationProfile);
  expect(
    find.text((await _profileL10n()).profileWallTitle),
    findsOneWidget,
    reason: 'a guest',
  );
}

Future<ClientAppHandle> _openEvent(WidgetTester tester) async {
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    seed: (_) async => sl<FakeEventWorld>().seedEvent(),
  );
  await app.open(ClientEventsPaths.eventPageOf('e-1'));
  expect(app.rootStack.last, EventPageRoute.name);
  return app;
}

/// The session of the signed-in viewer expired; "Sign in" is tapped.
Future<void> _expireAndAskToSignIn(WidgetTester tester) async {
  final l10n = await _l10n();
  await endSessionThroughTheApp(tester);
  expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);
  await tapAlertAction(tester, l10n.sessionExpiredSignIn);
  await settleApp(tester);
}

/// A guest on [tab] (its label) opens the flow with ⊕.
Future<ClientAppHandle> _askFromTab(WidgetTester tester, String tab) async {
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
  );
  await tapMainTab(tester, tab);
  await tapCreate(tester);
  _expectSignInShown(app);
  return app;
}

void main() {
  group('G1: a suspended account whose session expired signs in again '
      '(BRQ-01 A18, A19)', () {
    Future<ClientAppHandle> pumpSuspended(WidgetTester tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: _suspended,
      );
      expect(app.routeChain.last, AccountRestrictedRoute.name);
      return app;
    }

    testWidgets('over the account state: the flow opens, and signing in '
        'returns to the state', (tester) async {
      final app = await pumpSuspended(tester);

      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);

      await signInThroughTheApp(tester, account: _suspended);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.routeChain.last, AccountRestrictedRoute.name);
      expect(find.text('Spam'), findsOneWidget);
      expect(app.shows('MainNavigationRoute'), isFalse);
    });

    // The session end is checked before the account status (risk R4): the
    // guard refuses `/sign-in` to a restricted account, except after its
    // session ended.
    testWidgets('over the appeal form: the flow opens on top, and signing in '
        'returns to the form', (tester) async {
      final app = await pumpSuspended(tester);
      await app.open(ClientSafetyPaths.appealOf('case-1'));
      expect(app.rootStack.last, AppealFormRoute.name);

      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);

      await signInThroughTheApp(tester, account: _suspended);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name, AppealFormRoute.name]);
    });

    testWidgets('a suspended account whose session is intact cannot open the '
        'sign-in by path (D6)', (tester) async {
      final app = await pumpSuspended(tester);

      await app.open(ClientAuthPaths.signInWith());

      _expectNoFlow(app);
      expect(app.routeChain.last, AccountRestrictedRoute.name);
    });
  });

  group('G2: two quick taps open one flow (BRQ-01 S2)', () {
    testWidgets('on Join: Back leaves the one flow for the event', (
      tester,
    ) async {
      final events = await _eventsL10n();
      final app = await _openEvent(tester);
      final join = _button(events.eventActionJoin);
      await tester.ensureVisible(join);
      await tester.pump();

      // The start of the button: the debug dock floats over its end.
      final button = tester.getRect(join);
      await _tapTwice(tester, Offset(button.left + 24, button.center.dy));

      _expectSignInShown(app);

      await _back(tester);
      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name, EventPageRoute.name]);
    });

    testWidgets('on ⊕: Back leaves the one flow for the tab', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      final create = tester.getRect(createAction);

      await _tapTwice(tester, Offset(create.center.dx, create.top + 12));

      _expectSignInShown(app);

      await _back(tester);
      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('NotificationsTabRoute'), isTrue);
    });
  });

  group('G3: the session expired and the number has no account (BRQ-01 A18, '
      'S5)', () {
    Future<void> expectLeavingEndsOnTheGuestFeed(
      WidgetTester tester,
      ClientAppHandle app,
    ) async {
      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);

      await signInWithoutAccountThroughTheApp(tester);
      _expectRegistrationShown(app);

      await _back(tester);
      await _expectGuestFeed(tester, app);
    }

    testWidgets('from a tab: leaving the registration ends on the guest Feed', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);

      await expectLeavingEndsOnTheGuestFeed(tester, app);
    });

    testWidgets('above a pushed page: leaving the registration ends on the '
        'guest Feed with no page above it', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await app.open(ClientEventsPaths.createEvent());
      expect(app.rootStack.last, EventEditorRoute.name);

      await expectLeavingEndsOnTheGuestFeed(tester, app);
    });
  });

  group(
    'G4: a registration completed above a pushed page (BRQ-01 S5.5, AC4)',
    () {
      testWidgets(
        'the flow closes onto the page and the pending prompt shows',
        (
          tester,
        ) async {
          final events = await _eventsL10n();
          final app = await _openEvent(tester);
          await tapVisible(tester, _button(events.eventActionJoin));
          await signInWithoutAccountThroughTheApp(tester);
          _expectRegistrationShown(app);

          await fillRegistrationThroughTheApp(tester);
          await submitRegistrationThroughTheApp(tester);

          expect(
            sl<FakeRegistrationRemoteDataSource>().registrations,
            hasLength(1),
          );
          _expectNoFlow(app);
          expect(app.rootStack, [
            RootNavigationRoute.name,
            EventPageRoute.name,
          ]);
          expect(
            find.text(
              (await _authL10n()).pendingActionTitle(events.pendingJoinLabel),
            ),
            findsOneWidget,
          );
          expect(
            FakeCallControl.instance.calls(
              FakeParticipationRemoteDataSource.joinOp,
            ),
            0,
            reason: 'never silently (R4)',
          );
          expect(await _pending(tester), isNull, reason: 'taken: once');
        },
      );
    },
  );

  group('the registration from a tab (BRQ-01 S5, S11)', () {
    testWidgets('B4: it replaces the sign-in; Back returns to the same tab', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);

      await signInWithoutAccountThroughTheApp(tester);
      _expectRegistrationShown(app);
      expect(find.byType(DsPhoneField), findsNothing);

      await _back(tester);

      _expectNoFlow(app);
      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationNotifications), isTrue);
    });

    testWidgets('B5: a used registration token returns to the phone step', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);
      await signInWithoutAccountThroughTheApp(tester);
      await fillRegistrationThroughTheApp(tester);
      sl<FakeRegistrationRemoteDataSource>().knownTokens = const {};

      await submitRegistrationThroughTheApp(tester);

      expect(sl<FakeRegistrationRemoteDataSource>().registrations, isEmpty);
      expectRouteGone(app.router, RegistrationRoute.name);
      _expectSignInShown(app);
    });

    testWidgets('B6: a completed registration lands on the Feed', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await app.open(ClientAuthPaths.signInWith());
      await signInWithoutAccountThroughTheApp(tester);
      await fillRegistrationThroughTheApp(tester);

      await submitRegistrationThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.shows('FeedTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationFeed), isTrue);

      // Signing out later lands on the guest Feed without the flow.
      await signOutThroughTheApp(tester);
      await _expectGuestFeed(tester, app);
    });

    testWidgets('B6: a pending tab wins over the Feed', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationMyEvents);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallRegister),
      );
      await signInWithoutAccountThroughTheApp(tester);
      await fillRegistrationThroughTheApp(tester);

      await submitRegistrationThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.shows('MyEventsTabRoute'), isTrue);
      expect(_selected(tester, l10n.mainNavigationMyEvents), isTrue);
      expect(await _pending(tester), isNull);
    });
  });

  testWidgets('B7: the selected tab survives the session load after sign-in '
      '(BRQ-01 S2)', (tester) async {
    final l10n = await _l10n();
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
    );
    await tapMainTab(tester, l10n.mainNavigationNotifications);
    // No intent: nothing but the kept shell selects the tab again.
    await app.open(ClientAuthPaths.signInWith());
    expect(await _pending(tester), isNull);

    await signInThroughTheApp(tester);

    _expectNoFlow(app);
    expect(app.shows('NotificationsTabRoute'), isTrue);
    expect(_selected(tester, l10n.mainNavigationNotifications), isTrue);
    expect(
      find.text((await _notificationsL10n()).notificationsWallTitle),
      findsNothing,
    );
  });

  testWidgets('B8: signing in after the session expired returns to the same '
      'form with its values (BRQ-01 A18, AC13)', (tester) async {
    const title = 'Morning run';
    final events = await _eventsL10n();
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
      viewer: const ClientViewer.signedIn(),
    );
    await app.open(ClientEventsPaths.createEvent());
    await tapVisible(
      tester,
      find
          .bySemanticsLabel(
            events.eventEditorAddBlock(events.eventEditorSheetHeaderTitle),
          )
          .first,
    );
    await tester.enterText(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) =>
              widget is DsTextField &&
              widget.label == events.eventEditorTitleLabel,
        ),
        matching: find.byType(EditableText),
      ),
      title,
    );
    await settleApp(tester);
    await _back(tester);
    expect(find.text(title), findsOneWidget);
    final written = tester.element(find.text(title));

    await _expireAndAskToSignIn(tester);
    _expectSignInShown(app);
    await signInThroughTheApp(tester);

    _expectNoFlow(app);
    expect(app.rootStack, [RootNavigationRoute.name, EventEditorRoute.name]);
    expect(
      tester.element(find.text(title)),
      same(written),
      reason: 'the same form stayed mounted; it is not a restored draft',
    );
  });

  testWidgets('B13: a sign-in refused for a pending deletion shows its date; '
      '"Back to the app" returns to the guest Feed (BRQ-01 A19)', (
    tester,
  ) async {
    final profile = await _profileL10n();
    final dueOn = DateTime.utc(2026, 12, 24, 12);
    final app = await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
    );
    await app.open(ClientAuthPaths.signInWith());

    await signInThroughTheApp(
      tester,
      account: ClientViewer.deletionPending(dueOn: dueOn),
    );

    _expectNoFlow(app);
    expect(
      find.text(profile.userDeletionRequestedDueOn(dueOn)),
      findsOneWidget,
    );
    expect(find.text(profile.userDeletionSignOut), findsNothing);

    await tapClearOfDock(tester, _button(profile.userDeletionBackToApp));

    expect(find.text(profile.userDeletionRequestedDueOn(dueOn)), findsNothing);
    await _expectGuestFeed(tester, app);
  });

  group('G5: the session load fails after sign-in (D3, BRQ-01 S2, spec '
      '101-5)', () {
    testWidgets('above a page: the flow and the page close, the failure page '
        'shows and the intent stays stored', (tester) async {
      final l10n = await _l10n();
      final events = await _eventsL10n();
      final app = await _openEvent(tester);
      await tapVisible(tester, _button(events.eventActionJoin));
      _expectSignInShown(app);
      FakeCallControl.instance.failNextOffline(
        FakeUserProfileRemoteDataSource.getCurrentUserOp,
      );

      await signInThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(find.text(l10n.sessionLoadFailureTitle), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);
      expect(
        find.text(
          (await _authL10n()).pendingActionTitle(events.pendingJoinLabel),
        ),
        findsNothing,
        reason: 'nothing resumes on a failure',
      );
      expect(
        await _pending(tester),
        const PendingAction(type: PendingAction.joinEventType, eventId: 'e-1'),
        reason: 'the intent stays for the next sign-in',
      );
    });

    testWidgets('from a tab: the flow closes and the failure page shows', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);
      FakeCallControl.instance.failNextOffline(
        FakeUserProfileRemoteDataSource.getCurrentUserOp,
      );

      await signInThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(find.text(l10n.sessionLoadFailureTitle), findsOneWidget);
    });
  });

  group('G6: another account signs in after the session expired (D4, '
      'BRQ-01 S2)', () {
    testWidgets('over an open event form: the form closes and the person '
        'lands on the Feed', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await app.open(ClientEventsPaths.createEvent());
      expect(app.rootStack, [RootNavigationRoute.name, EventEditorRoute.name]);

      await _expireAndAskToSignIn(tester);
      _expectSignInShown(app);
      await signInThroughTheApp(
        tester,
        account: const ClientViewer.signedIn(userId: 'user-2'),
      );

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('FeedTabRoute'), isTrue);
      expect(find.byType(DsPhoneField, skipOffstage: false), findsNothing);
    });
  });

  group('the sign-in swapped for the registration during a re-sign-in (D7, '
      'BRQ-01 A18, S5)', () {
    testWidgets('the flow counts as open and the stale user stays under it; '
        'completing the registration lands on the Feed', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        // Not the user the registration creates (`user-1`).
        viewer: const ClientViewer.signedIn(userId: 'old-user'),
      );
      await app.open(ClientEventsPaths.createEvent());
      await _expireAndAskToSignIn(tester);

      await signInWithoutAccountThroughTheApp(tester);

      _expectRegistrationShown(app);
      expect(app.rootStack, [
        RootNavigationRoute.name,
        EventEditorRoute.name,
        RegistrationRoute.name,
      ], reason: 'the stale user and its form stay under the registration');

      await fillRegistrationThroughTheApp(tester);
      await submitRegistrationThroughTheApp(tester);

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('FeedTabRoute'), isTrue);
    });
  });

  group('a later step opened by path (BRQ-01 AC22, risk R5)', () {
    testWidgets('does nothing while the flow is open', (tester) async {
      final l10n = await _l10n();
      final app = await _askFromTab(tester, l10n.mainNavigationNotifications);
      final before = app.rootStack;

      await app.open('${ClientAuthPaths.signIn}/code');

      expect(app.rootStack, before);
      _expectSignInShown(app);
    });

    testWidgets('opens nothing for a guest', (tester) async {
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await app.open('${ClientAuthPaths.signUp}/profile');

      _expectNoFlow(app);
      expect(app.rootStack, [RootNavigationRoute.name]);
    });
  });
}
