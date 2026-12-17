import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:client_profile/client_profile.dart';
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

/// The sign-in flow and the registration open above a page pushed over the
/// root, never under it (BRQ-01 S2, S11, AC4, AC13, AC20; BRQ-07 S5; spec
/// 101-7): the guest sees the flow at once, backing out returns to the page
/// with nothing sent, and completing the sign-in resumes the pending intent
/// once.
const _en = Locale('en');

Future<ClientAppLocalizations> _l10n() =>
    ClientAppLocalizations.delegate.load(_en);

Future<ClientAuthLocalizations> _authL10n() =>
    ClientAuthLocalizations.delegate.load(_en);

Future<ClientEventsLocalizations> _eventsL10n() =>
    ClientEventsLocalizations.delegate.load(_en);

Future<SharedLocalizations> _sharedL10n([
  Locale locale = const Locale('en'),
]) => SharedLocalizations.delegate.load(locale);

Future<PendingIntent?> _pending(WidgetTester tester) async {
  final either = await tester.runAsync(() => sl<PendingIntentStore>().peek());
  return either?.fold((_) => null, (intent) => intent);
}

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is DsButton && widget.label == label,
  description: 'DsButton "$label"',
);

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is DsIconButton && widget.semanticLabel == label,
  description: 'DsIconButton "$label"',
);

/// The first screen of the sign-in flow, on screen.
Finder get _signInFlow => find.byType(DsPhoneField);

int _routeCount(ClientAppHandle app, String name) =>
    app.rootStack.where((route) => route == name).length;

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settleApp(tester);
}

void _expectFlowAbove(ClientAppHandle app, String pageRoute, {String? reason}) {
  expect(
    app.rootStack.last,
    AuthWrapperRoute.name,
    reason: '${reason ?? ''} the flow is the top of the root stack',
  );
  expect(_signInFlow, findsOneWidget, reason: 'the guest sees the flow');
  expect(app.rootStack, contains(pageRoute), reason: 'the page is underneath');
}

void _expectBackOnPage(ClientAppHandle app, String pageRoute) {
  expect(app.rootStack.last, pageRoute, reason: 'back returns to the page');
  expect(app.shows(AuthWrapperRoute.name), isFalse);
  expect(_signInFlow, findsNothing);
  expect(_routeCount(app, pageRoute), 1);
}

/// One place a guest asks to sign in from, over a page above the root.
class _Entry {
  const _Entry({
    required this.name,
    required this.path,
    required this.pageRoute,
    required this.intent,
    required this.ask,
    required this.resumes,
    this.seed,
    this.confirms,
  });

  final String name;
  final String path;
  final String pageRoute;
  final PendingIntent intent;

  /// Opens the world the page needs.
  final Future<void> Function(ClientFakeEnvironment env)? seed;

  /// The guest's tap that asks for the sign-in.
  final Future<void> Function(WidgetTester tester) ask;

  /// The label of the confirmation a pending action asks first (R4); null
  /// for a destination, which opens without a prompt.
  final Future<String> Function(
    ClientAppLocalizations app,
    ClientEventsLocalizations events,
  )?
  confirms;

  /// What proves the intent resumed, once, after sign-in.
  final void Function(ClientAppHandle app) resumes;
}

Future<void> _seedEvent(ClientFakeEnvironment env) async =>
    sl<FakeEventWorld>().seedEvent();

Future<void> _seedPrivateEvent(ClientFakeEnvironment env) async {
  sl<FakeEventWorld>().seedEvent(type: 'private');
  sl<FakeInvitationRemoteDataSource>().seedLink('e-1');
}

final _entries = <_Entry>[
  _Entry(
    name: 'Join on the event page',
    path: ClientEventsPaths.eventPageOf('e-1'),
    pageRoute: EventPageRoute.name,
    intent: const PendingAction(
      type: PendingAction.joinEventType,
      eventId: 'e-1',
    ),
    seed: _seedEvent,
    ask: (tester) async {
      final l10n = await _eventsL10n();
      await tapVisible(tester, _button(l10n.eventActionJoin));
    },
    confirms: (_, events) async => events.pendingJoinLabel,
    resumes: (app) {
      expect(
        FakeCallControl.instance.calls(
          FakeParticipationRemoteDataSource.joinOp,
        ),
        1,
      );
      expect(app.rootStack.last, EventPageRoute.name);
      expect(_routeCount(app, EventPageRoute.name), 1, reason: 'no stale copy');
    },
  ),
  _Entry(
    name: 'Save on the event page',
    path: ClientEventsPaths.eventPageOf('e-1'),
    pageRoute: EventPageRoute.name,
    intent: const PendingAction(
      type: PendingAction.saveEventType,
      eventId: 'e-1',
    ),
    seed: _seedEvent,
    ask: (tester) async {
      final l10n = await _eventsL10n();
      await tapVisible(tester, _iconButton(l10n.eventSaveAdd));
    },
    confirms: (_, events) async => events.pendingSaveLabel,
    resumes: (app) {
      expect(
        FakeCallControl.instance.calls(FakeEventSaveRepository.setSavedOp),
        1,
      );
      expect(app.rootStack.last, EventPageRoute.name);
      expect(_routeCount(app, EventPageRoute.name), 1, reason: 'no stale copy');
    },
  ),
  _Entry(
    name: 'Sign in on the profile wall',
    path: ClientProfilePaths.publicProfileOf('u-2'),
    pageRoute: ProfileWallRoute.name,
    intent: const PendingDestination.profile('u-2'),
    ask: (tester) async {
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );
    },
    resumes: (app) {
      expect(app.rootStack.last, PublicProfileRoute.name);
      expect(app.rootStack, isNot(contains(ProfileWallRoute.name)));
    },
  ),
  _Entry(
    name: 'Sign in on the request wall',
    path: ClientProfilePaths.requestDetailOf('r-1'),
    pageRoute: RequestWallRoute.name,
    intent: const PendingDestination.request('r-1'),
    ask: (tester) async {
      await tapVisible(
        tester,
        find.text((await _sharedL10n()).registrationWallSignIn),
      );
    },
    resumes: (app) {
      expect(
        app.shows(RequestDetailRoute.name) || app.shows(MyRequestsRoute.name),
        isTrue,
      );
      expect(app.rootStack, isNot(contains(RequestWallRoute.name)));
    },
  ),
  _Entry(
    name: 'Join on the private invitation',
    path: ClientEventsPaths.privateInviteOf('tok-1'),
    pageRoute: PrivateInviteRoute.name,
    intent: const PendingAction(
      type: PendingAction.joinPrivateLinkType,
      token: 'tok-1',
    ),
    seed: _seedPrivateEvent,
    ask: (tester) async {
      final l10n = await _eventsL10n();
      await tapVisible(tester, _button(l10n.privateInviteJoin));
    },
    confirms: (_, events) async => events.pendingJoinPrivateLabel,
    resumes: (app) {
      expect(
        FakeCallControl.instance.calls(
          FakeInvitationRemoteDataSource.redeemPrivateLinkOp,
        ),
        1,
      );
      expect(app.rootStack.last, EventPageRoute.name);
      expect(app.rootStack, isNot(contains(PrivateInviteRoute.name)));
    },
  ),
];

Future<ClientAppHandle> _openEntry(WidgetTester tester, _Entry entry) async {
  final app = await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    seed: entry.seed,
  );
  await app.open(entry.path);
  expect(
    app.rootStack.last,
    entry.pageRoute,
    reason: '${entry.name}: the page',
  );
  return app;
}

void main() {
  group('a guest asks to sign in from a page above the root', () {
    for (final entry in _entries) {
      group(entry.name, () {
        testWidgets('the flow shows on top of the page, the intent is '
            'stored', (tester) async {
          final app = await _openEntry(tester, entry);

          await entry.ask(tester);

          _expectFlowAbove(app, entry.pageRoute);
          expect(await _pending(tester), entry.intent);
        });

        testWidgets('backing out returns to the same page and sends nothing', (
          tester,
        ) async {
          final app = await _openEntry(tester, entry);
          final sentBefore = FakeCallControl.instance.totalCalls;
          await entry.ask(tester);
          _expectFlowAbove(app, entry.pageRoute);

          await _back(tester);

          _expectBackOnPage(app, entry.pageRoute);
          expect(
            FakeCallControl.instance.totalCalls,
            sentBefore,
            reason: 'no request left the app',
          );
          // The request is over: asking again shows the flow again.
          await entry.ask(tester);
          _expectFlowAbove(app, entry.pageRoute, reason: 'the second time');
        });

        testWidgets('signing in resumes the intent once', (tester) async {
          final l10n = await _l10n();
          final events = await _eventsL10n();
          final app = await _openEntry(tester, entry);
          await entry.ask(tester);

          await signInThroughTheApp(tester);

          final confirms = entry.confirms;
          if (confirms != null) {
            final auth = await _authL10n();
            final title = auth.pendingActionTitle(await confirms(l10n, events));
            expect(
              find.text(title),
              findsOneWidget,
              reason: 'never silently (BRQ-01 R4)',
            );
            expect(app.shows(AuthWrapperRoute.name), isFalse);
            await tapAlertAction(tester, auth.pendingActionConfirm);
            await settleApp(tester, seconds: 3);
          }

          entry.resumes(app);
          expect(app.shows(AuthWrapperRoute.name), isFalse);
          expect(await _pending(tester), isNull, reason: 'taken: once');
        });
      });
    }
  });

  group('a number with no account opens the registration above the page '
      '(BRQ-01 S5, S11)', () {
    testWidgets('the registration replaces the sign-in on top, and backing '
        'out returns to the page', (tester) async {
      final app = await _openEntry(tester, _entries.first);
      await _entries.first.ask(tester);

      await signInWithoutAccountThroughTheApp(tester);

      expect(app.rootStack.last, RegistrationRoute.name);
      expect(app.rootStack, contains(EventPageRoute.name));
      expect(app.rootStack, isNot(contains(AuthWrapperRoute.name)));
      expect(_signInFlow, findsNothing);

      await _back(tester);
      // The registration steps pop first; leave the flow entirely.
      while (app.shows(RegistrationRoute.name)) {
        final before = app.routeChain.length;
        await _back(tester);
        if (app.routeChain.length == before &&
            app.shows(RegistrationRoute.name)) {
          break;
        }
      }

      _expectBackOnPage(app, EventPageRoute.name);
      expect(
        FakeCallControl.instance.calls(
          FakeParticipationRemoteDataSource.joinOp,
        ),
        0,
      );
    });
  });

  group('the session expires over a page above the root (BRQ-01 A18, '
      'AC13)', () {
    Future<(ClientAppHandle, ClientAppLocalizations)> openEditor(
      WidgetTester tester,
    ) async {
      final l10n = await _l10n();
      final app = await pumpClientApp(
        tester,
        app: const App(),
        registerApp: registerSessionObjects,
        viewer: const ClientViewer.signedIn(),
      );
      await app.open(ClientEventsPaths.createEvent());
      expect(app.shows(EventEditorRoute.name), isTrue);
      return (app, l10n);
    }

    testWidgets('"Sign in" shows the flow on top of the event form; signing '
        'in closes it onto the same form', (tester) async {
      final (app, l10n) = await openEditor(tester);
      final form = app.rootStack.last;
      await endSessionThroughTheApp(tester);
      expect(find.text(l10n.sessionExpiredTitle), findsOneWidget);

      await tapAlertAction(tester, l10n.sessionExpiredSignIn);
      await settleApp(tester);

      _expectFlowAbove(app, form);

      await signInThroughTheApp(tester);

      expect(app.rootStack.last, form, reason: 'the same form, still mounted');
      expect(app.shows(AuthWrapperRoute.name), isFalse);
      expect(_routeCount(app, form), 1);
      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
      expect(await _pending(tester), isNull, reason: 'resumes nothing');
    });

    testWidgets('"Not now" closes the form and lands on the Feed', (
      tester,
    ) async {
      final (app, l10n) = await openEditor(tester);
      await endSessionThroughTheApp(tester);

      await tapAlertAction(tester, l10n.sessionExpiredNotNow);
      await settleApp(tester, seconds: 3);

      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('FeedTabRoute'), isTrue);
      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
    });

    testWidgets('revoked: OK closes the form and lands on the Feed', (
      tester,
    ) async {
      final (app, l10n) = await openEditor(tester);
      await endSessionThroughTheApp(tester, errorCode: 'SESSION_REVOKED');
      expect(find.text(l10n.sessionRevokedTitle), findsOneWidget);

      await tapAlertAction(tester, l10n.sessionRevokedOk);
      await settleApp(tester, seconds: 3);

      expect(app.rootStack, [RootNavigationRoute.name]);
      expect(app.shows('FeedTabRoute'), isTrue);
    });

    testWidgets('closing the flow without signing in ends in guest mode, '
        'with no dialog left and nothing sent', (tester) async {
      final (app, l10n) = await openEditor(tester);
      final form = app.rootStack.last;
      await endSessionThroughTheApp(tester);
      await tapAlertAction(tester, l10n.sessionExpiredSignIn);
      await settleApp(tester);
      _expectFlowAbove(app, form);
      final sent = <String>[];
      FakeCallControl.instance.onCall = sent.add;

      await _back(tester);

      expect(app.shows(AuthWrapperRoute.name), isFalse);
      expect(_signInFlow, findsNothing);
      expect(find.text(l10n.sessionExpiredTitle), findsNothing);
      expect(
        app.rootStack,
        [RootNavigationRoute.name],
        reason: 'the form of the signed-out user is closed: the Feed (101-5)',
      );
      expect(app.shows('FeedTabRoute'), isTrue);
      // The Feed reloads as a guest (BRQ-01 S2, AC4); no sign-in request goes.
      expect(sent.where((op) => op.startsWith('auth.')), isEmpty);
    });
  });
}
