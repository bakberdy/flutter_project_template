import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_session_end.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Future<ClientAppLocalizations> _l10n([
  Locale locale = const Locale('en'),
]) => ClientAppLocalizations.delegate.load(locale);

Future<ClientAuthLocalizations> _authL10n([
  Locale locale = const Locale('en'),
]) => ClientAuthLocalizations.delegate.load(locale);

Future<ClientEventsLocalizations> _eventsL10n([
  Locale locale = const Locale('en'),
]) => ClientEventsLocalizations.delegate.load(locale);

Future<ClientChatsLocalizations> _chatsL10n([
  Locale locale = const Locale('en'),
]) => ClientChatsLocalizations.delegate.load(locale);

/// The prompt that offers the create-event action after sign-in.
Future<String> _createEventPrompt() async => (await _authL10n())
    .pendingActionTitle((await _eventsL10n()).pendingActionCreateEvent);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

Future<ClientNotificationsLocalizations> _notificationsL10n([
  Locale locale = const Locale('en'),
]) => ClientNotificationsLocalizations.delegate.load(locale);

Future<ClientProfileLocalizations> _profileL10n([
  Locale locale = const Locale('en'),
]) => ClientProfileLocalizations.delegate.load(locale);

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(() => sl<PendingIntentStore>().peek());
  return either?.fold((_) => null, (intent) => intent);
}

Future<void> _savePending(WidgetTester tester, PendingIntent intent) async {
  await tester.runAsync(() => sl<PendingIntentStore>().save(intent));
}

/// One pending intent of a guest and how the app resumes it after sign-in
/// (BRQ-01 S2, S11, R4, AC4; spec 101-7).
class _Action {
  const _Action(this.name, this.intent, this.label, this.runs);

  final String name;
  final PendingAction intent;

  /// The label the confirmation prompt names.
  final String Function(
    ClientEventsLocalizations events,
    ClientChatsLocalizations chats,
  )
  label;

  /// What proves the handler ran (once) after Confirm.
  final void Function(ClientAppHandle app) runs;
}

final _actions = <_Action>[
  _Action(
    'create_event',
    const PendingAction(type: PendingAction.createEventType),
    (e, _) => e.pendingActionCreateEvent,
    (app) => expect(app.shows(EventEditorRoute.name), isTrue),
  ),
  _Action(
    'open_chat',
    const PendingAction(type: PendingAction.openChatType, eventId: 'e-1'),
    (_, c) => c.pendingActionOpenChat,
    (app) => expect(app.shows(ChatRoute.name), isTrue),
  ),
  _Action(
    'join',
    const PendingAction(type: PendingAction.joinEventType, eventId: 'e-1'),
    (e, _) => e.pendingJoinLabel,
    (app) => expect(
      FakeCallControl.instance.calls(FakeParticipationRemoteDataSource.joinOp),
      1,
    ),
  ),
  _Action(
    'save',
    const PendingAction(type: PendingAction.saveEventType, eventId: 'e-1'),
    (e, _) => e.pendingSaveLabel,
    (app) => expect(
      FakeCallControl.instance.calls(FakeEventSaveRepository.setSavedOp),
      1,
    ),
  ),
];

void main() {
  group('resume after sign-in: a wall or an event asks, the user returns '
      'where the spec says (BRQ-01 S2, S11, R4)', () {
    for (final tab in [
      (ClientMainTab.myEvents, 'MyEventsTabRoute'),
      (ClientMainTab.notifications, 'NotificationsTabRoute'),
      (ClientMainTab.profile, 'ProfileTabRoute'),
    ]) {
      testWidgets('the ${tab.$1.name} wall: the tab opens, once, with no '
          'prompt', (tester) async {
        final l10n = await _l10n();
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );
        await tapMainTab(
          tester,
          switch (tab.$1) {
            ClientMainTab.myEvents => l10n.mainNavigationMyEvents,
            ClientMainTab.notifications => l10n.mainNavigationNotifications,
            _ => l10n.mainNavigationProfile,
          },
        );
        await tapVisible(
          tester,
          find.text((await _sharedL10n()).registrationWallSignIn),
        );
        expect(await _pending(tester), PendingDestination.tab(tab.$1));

        await signInThroughTheApp(tester);

        expect(app.shows(tab.$2), isTrue);
        expect(
          find.text((await _sharedL10n()).registrationWallRegister),
          findsNothing,
        );
        expect(await _pending(tester), isNull, reason: 'taken: resumes once');
        expect(
          find.text(await _createEventPrompt()),
          findsNothing,
        );
      });
    }

    // BRQ-01 S11 step 3-4, AC20: Register / Sign in on the wall of a profile
    // or a request opens the sign-in flow and keeps the destination. The
    // flow shows above the wall (a root-level route), not under it.
    for (final wall in [
      (
        'profile',
        ClientProfilePaths.publicProfileOf('u-2'),
        ProfileWallRoute.name,
        const PendingDestination.profile('u-2'),
      ),
      (
        'request',
        ClientProfilePaths.requestDetailOf('r-1'),
        RequestWallRoute.name,
        const PendingDestination.request('r-1'),
      ),
    ]) {
      testWidgets(
        'the ${wall.$1} wall: Sign in opens the flow over the wall',
        (tester) async {
          final app = await pumpClientApp(
            tester,
            app: const App(),
            registerApp: registerSessionObjects,
          );
          await app.open(wall.$2);
          expect(app.shows(wall.$3), isTrue);

          await tapVisible(
            tester,
            find.text((await _sharedL10n()).registrationWallSignIn),
          );

          expect(await _pending(tester), wall.$4);
          expect(app.shows(AuthWrapperRoute.name), isTrue);
        },
      );
    }

    // What resumes once the user is signed in does not depend on the page
    // the guest started from: the intent is stored first, then resumed.
    testWidgets('a stored profile destination opens that profile, once, with '
        'no wall left', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );
      await _savePending(tester, const PendingDestination.profile('u-2'));

      await signInThroughTheApp(tester);

      expect(app.shows(PublicProfileRoute.name), isTrue);
      expect(app.rootStack, isNot(contains(ProfileWallRoute.name)));
      expect(await _pending(tester), isNull);
    });

    testWidgets('a stored request destination opens that request, once', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );
      await _savePending(tester, const PendingDestination.request('r-1'));

      await signInThroughTheApp(tester);

      expect(
        app.shows(RequestDetailRoute.name) || app.shows(MyRequestsRoute.name),
        isTrue,
      );
      expect(app.rootStack, isNot(contains(RequestWallRoute.name)));
      expect(await _pending(tester), isNull);
    });

    for (final action in _actions) {
      testWidgets('${action.name}: asks first, Confirm runs it once', (
        tester,
      ) async {
        final l10n = await _l10n();
        final auth = await _authL10n();
        final events = await _eventsL10n();
        final chats = await _chatsL10n();
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );
        await tapMainTab(tester, l10n.mainNavigationProfile);
        await tapVisible(
          tester,
          find.text((await _sharedL10n()).registrationWallSignIn),
        );
        await _savePending(tester, action.intent);

        await signInThroughTheApp(tester);

        final title = auth.pendingActionTitle(action.label(events, chats));
        expect(find.text(title), findsOneWidget, reason: 'never silently (R4)');
        expect(app.shows(EventEditorRoute.name), isFalse);

        await tapAlertAction(tester, auth.pendingActionConfirm);
        await settleApp(tester, seconds: 3);

        action.runs(app);
        expect(find.text(title), findsNothing);
        expect(await _pending(tester), isNull);
      });

      testWidgets('${action.name}: Cancel discards it and runs nothing', (
        tester,
      ) async {
        final l10n = await _l10n();
        final app = await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
        );
        await tapMainTab(tester, l10n.mainNavigationProfile);
        await tapVisible(
          tester,
          find.text((await _sharedL10n()).registrationWallSignIn),
        );
        await _savePending(tester, action.intent);
        await signInThroughTheApp(tester);

        await tapAlertAction(tester, (await _authL10n()).pendingActionCancel);
        await settleApp(tester);

        expect(app.shows(EventEditorRoute.name), isFalse);
        expect(app.shows(ChatRoute.name), isFalse);
        expect(
          FakeCallControl.instance.calls(
            FakeParticipationRemoteDataSource.joinOp,
          ),
          0,
        );
        expect(
          FakeCallControl.instance.calls(FakeEventSaveRepository.setSavedOp),
          0,
        );
        expect(await _pending(tester), isNull);
      });
    }

    testWidgets('⊕ after a wall keeps only the newest intent (R4: one '
        'pending item)', (tester) async {
      final l10n = await _l10n();
      await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationMyEvents);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );
      await tester.binding.handlePopRoute();
      await settleApp(tester);

      await tapCreate(tester);

      expect(
        await _pending(tester),
        const PendingAction(type: PendingAction.createEventType),
      );
    });

    testWidgets('an account that is not active resumes nothing', (
      tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );
      await tapMainTab(tester, l10n.mainNavigationMyEvents);
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );
      await _savePending(
        tester,
        const PendingAction(type: PendingAction.createEventType),
      );

      await signInThroughTheApp(tester, account: const ClientViewer.banned());

      expect(app.shows('AccountRestrictedRoute'), isTrue);
      expect(app.shows(EventEditorRoute.name), isFalse);
      expect(
        find.text(await _createEventPrompt()),
        findsNothing,
      );
      expect(await _pending(tester), isNull);
    });
  });

  group('sign-out (BRQ-01 S9; spec 101-5)', () {
    testWidgets('lands on the guest Feed, clears the tokens and the pending '
        'intent', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);
      await _savePending(
        tester,
        const PendingAction(type: PendingAction.createEventType),
      );

      await signOutThroughTheApp(tester);

      expect(app.shows('FeedTabRoute'), isTrue);
      expect(await _pending(tester), isNull);
      expect(
        await tester.runAsync(() => sl<TokenStorage>().containsRefreshToken()),
        isFalse,
      );
      // A guest again: the protected tabs are walls.
      await tapMainTab(tester, l10n.mainNavigationProfile);
      expect(
        find.text((await _profileL10n()).profileWallTitle),
        findsOneWidget,
      );
    });
  });

  group('the session ends (BRQ-01 A18, A19; spec 101-5)', () {
    testWidgets('expired: one "Sign in" dialog over the same screen, however '
        'many requests fail', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);

      await endSessionThroughTheApp(tester, requests: 3);

      expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);
      expect(alertAction(l10n.sessionExpiredSignIn), findsOneWidget);
      expect(alertAction(l10n.sessionExpiredNotNow), findsOneWidget);
      // The screen stays mounted under the dialog (AC13).
      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(
        find.text((await _notificationsL10n()).notificationsWallTitle),
        findsNothing,
      );
    });

    testWidgets('"Not now" returns to the guest shell', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await endSessionThroughTheApp(tester);

      await tapAlertAction(tester, l10n.sessionExpiredNotNow);
      await settleApp(tester, seconds: 3);

      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
      expect(app.shows('FeedTabRoute'), isTrue);
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      expect(
        find.text((await _notificationsL10n()).notificationsWallTitle),
        findsOneWidget,
      );
    });

    testWidgets('"Sign in" with the same account closes onto the same screen '
        'and resumes nothing', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, l10n.sessionExpiredSignIn);
      await settleApp(tester);
      expect(app.shows(AuthWrapperRoute.name), isTrue);

      await signInThroughTheApp(tester);

      expect(app.shows('NotificationsTabRoute'), isTrue);
      expect(app.shows(AuthWrapperRoute.name), isFalse);
      expect(
        find.text(await _createEventPrompt()),
        findsNothing,
      );
    });

    testWidgets('"Sign in" as another account rebuilds on the Feed and drops '
        'the pending intent (spec 101-7 D6)', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationNotifications);
      await _savePending(
        tester,
        const PendingAction(type: PendingAction.createEventType),
      );
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, l10n.sessionExpiredSignIn);
      await settleApp(tester);

      await signInThroughTheApp(
        tester,
        account: const ClientViewer.signedIn(userId: 'user-2'),
      );

      expect(app.shows('FeedTabRoute'), isTrue);
      expect(await _pending(tester), isNull);
      expect(app.shows(EventEditorRoute.name), isFalse);
      expect(
        find.text(await _createEventPrompt()),
        findsNothing,
      );
    });

    testWidgets('revoked: "You were signed out" with OK, then the guest '
        'shell', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await tapMainTab(tester, l10n.mainNavigationProfile);

      await endSessionThroughTheApp(tester, errorCode: 'SESSION_REVOKED');

      expect(find.text(l10n.sessionRevokedTitle), findsOneWidget);
      expect(alertAction(l10n.sessionExpiredSignIn), findsNothing);
      await tapAlertAction(tester, l10n.sessionRevokedOk);
      await settleApp(tester, seconds: 3);
      expect(find.text(l10n.sessionRevokedTitle), findsNothing);
      expect(app.shows('FeedTabRoute'), isTrue);
    });

    for (final locale in const [Locale('ru'), Locale('kk')]) {
      testWidgets('the expired dialog speaks ${locale.languageCode}', (
        tester,
      ) async {
        final l10n = await _l10n(locale);
        await pumpClientApp(
          tester,
          app: const App(),
          registerApp: registerSessionObjects,
          viewer: const ClientViewer.signedIn(),
          locale: locale,
        );

        await endSessionThroughTheApp(tester);

        expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);
        expect(alertAction(l10n.sessionExpiredSignIn), findsOneWidget);
      });
    }

    testWidgets('a guest has no session to end: no dialog', (tester) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
      );

      await endSessionThroughTheApp(tester);

      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
      expect(app.shows('FeedTabRoute'), isTrue);
    });
  });
}
