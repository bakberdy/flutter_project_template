import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockStackRouter extends Mock implements StackRouter {}

class _FakeRoute extends Fake implements RouteData<dynamic> {
  _FakeRoute(this.name);

  @override
  final String name;

  // A route the test opened by name only: never the same page as a match.
  @override
  String get match => '';

  @override
  Parameters get params => const Parameters({});

  @override
  Parameters get queryParams => const Parameters({});

  @override
  Object? get args => null;
}

class _FakePage extends Fake implements AutoRoutePage<dynamic> {
  _FakePage(String name) : routeData = _FakeRoute(name);

  @override
  final RouteData<dynamic> routeData;
}

class _MockPendingWriter extends Mock implements PendingIntentWriter {}

class _FakeRouteMatch extends Fake implements RouteMatch<dynamic> {}

RouteData<dynamic> _routeNamed(String name) => _FakeRoute(name);

void main() {
  late bool signedIn;
  late bool phoneVerified;
  late bool sessionEnded;
  UserStatus? statusOf;
  late List<String> openRoutes;
  late List<String> pushed;
  late List<Completer<void>> frames;
  late _MockPendingWriter writer;
  late _MockStackRouter stackRouter;
  late ClientAppRouteGuard guard;
  late ClientAppRouter router;
  late List<String> log;

  setUpAll(() {
    registerFallbackValue(const PendingAction(type: 'x'));
    registerFallbackValue(_FakeRouteMatch());
  });

  setUp(() {
    signedIn = false;
    phoneVerified = false;
    log = [];
    sessionEnded = false;
    statusOf = null;
    openRoutes = [];
    pushed = [];
    frames = [];
    writer = _MockPendingWriter();
    when(() => writer.write(any())).thenAnswer((_) async {
      // The sign-in flow must not be pushed before the intent is written.
      log.add('write:${pushed.contains(ClientAuthPaths.signIn)}');
    });
    stackRouter = _MockStackRouter();
    when(() => stackRouter.stack).thenAnswer(
      (_) => [for (final name in openRoutes) _FakePage(name)],
    );
    when(
      () => stackRouter.pushPath(any(), onFailure: any(named: 'onFailure')),
    ).thenAnswer((invocation) async {
      pushed.add(invocation.positionalArguments.single as String);
      return null;
    });
    when(() => stackRouter.removeWhere(any())).thenAnswer((invocation) {
      final test =
          invocation.positionalArguments.single
              as bool Function(RouteData<dynamic>);
      openRoutes.removeWhere((name) => test(_FakeRoute(name)));
      return true;
    });
    guard = ClientAppRouteGuard(
      isSignedIn: () => signedIn,
      isPhoneVerified: () => phoneVerified,
      pendingWriter: writer,
      accountStatus: () => statusOf,
      sessionEnded: () => sessionEnded,
      nextFrame: () {
        final frame = Completer<void>();
        frames.add(frame);
        return frame.future;
      },
    );
    router = ClientAppRouter(routeGuard: guard);
    addTearDown(router.dispose);
  });

  RouteMatch<dynamic> matchOf(String path) {
    final matches = router.matcher.match(path);
    if (matches == null || matches.isEmpty) {
      throw StateError('No route matches $path');
    }
    return matches.first;
  }

  /// Runs the guard for [path] the way the router does and returns whether
  /// the navigation continues.
  Future<bool> navigate(String path) async {
    final match = matchOf(path);
    final completer = Completer<ResolverResult>();
    guard.onNavigation(
      NavigationResolver(stackRouter, completer, match),
      stackRouter,
    );
    final result = await completer.future;
    await pumpEventQueue();
    if (result.continueNavigation) openRoutes.add(match.name);
    return result.continueNavigation;
  }

  /// A frame ends: the guard forgets the pushes it waited for.
  Future<void> frame() async {
    for (final frame in frames) {
      if (!frame.isCompleted) frame.complete();
    }
    await pumpEventQueue();
  }

  String? pushedPath() {
    final captured = verify(
      () => stackRouter.pushPath(
        captureAny(),
        onFailure: any(named: 'onFailure'),
      ),
    ).captured;
    return captured.isEmpty ? null : captured.single as String;
  }

  void expectNothingPushed() => verifyNever(
    () => stackRouter.pushPath(any(), onFailure: any(named: 'onFailure')),
  );

  /// The guest was sent to `/sign-in` once, and nothing else was pushed.
  void expectSignInPushed() => expect(pushed, [ClientAuthPaths.signIn]);

  group('routes resolve', () {
    final cases = <String, String>{
      ClientEventsPaths.eventPageOf('e1'): EventPageRoute.name,
      ClientProfilePaths.publicProfileOf('u1'): PublicProfileRoute.name,
      ClientProfilePaths.profileWallOf('u1'): ProfileWallRoute.name,
      ClientProfilePaths.requestWallOf('r1'): RequestWallRoute.name,
      ClientAuthPaths.signInWith(): AuthWrapperRoute.name,
      ClientAuthPaths.signUp: RegistrationRoute.name,
      ClientProfilePaths.deletionNoticeDue(): DeletionNoticeRoute.name,
      ClientAuthPaths.phoneVerification: PhoneVerificationWrapperRoute.name,
    };
    for (final MapEntry(key: path, value: name) in cases.entries) {
      test('$path resolves to $name', () {
        expect(matchOf(path).name, name);
      });
    }
  });

  group('primitive arguments arrive intact', () {
    test('the event id reaches the event page route', () {
      final match = matchOf(
        ClientEventsPaths.eventPageOf('e-1_x'),
      );

      expect(match.name, EventPageRoute.name);
      expect(match.params.getString('eventId'), 'e-1_x');
    });

    test('the user id reaches the wall and the profile', () {
      for (final path in [
        ClientProfilePaths.profileWallOf('u-1_x'),
        ClientProfilePaths.publicProfileOf('u-1_x'),
      ]) {
        expect(
          matchOf(path).params.getString('userId'),
          'u-1_x',
          reason: path,
        );
      }
    });

    test('query values reach the report route', () {
      final path = ClientSafetyPaths.reportOf(
        kind: ReportTargetKind.event.name,
        targetId: 'e1',
        subject: 'a & b',
      );
      final query = matchOf(path).queryParams;

      expect(query.getString('kind'), ReportTargetKind.event.name);
      expect(query.getString('targetId'), 'e1');
      expect(query.getString('subject'), 'a & b');
    });
  });

  group('the sign-in flow and the registration (BRQ-01 R18, AC22)', () {
    test('/sign-in opens for a guest', () async {
      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
      expectNothingPushed();
    });

    test('/sign-up opens for a guest', () async {
      expect(await navigate(ClientAuthPaths.signUp), isTrue);
    });

    test('/sign-in opens over the registration and removes it', () async {
      openRoutes.add(RegistrationRoute.name);

      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
      expect(openRoutes, [AuthWrapperRoute.name]);
    });

    test('/sign-up opens over the sign-in and removes it', () async {
      openRoutes.add(AuthWrapperRoute.name);

      expect(await navigate(ClientAuthPaths.signUp), isTrue);
      expect(openRoutes, [RegistrationRoute.name]);
    });

    test('opening one removes the deletion notice too', () async {
      openRoutes.add(DeletionNoticeRoute.name);

      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
      expect(openRoutes, [AuthWrapperRoute.name]);
    });

    test('a flow that is open is not opened twice', () async {
      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
      await frame();

      expect(await navigate(ClientAuthPaths.signInWith()), isFalse);
      expect(openRoutes, [AuthWrapperRoute.name]);
    });

    test('two pushes in the same turn open one flow', () async {
      final first = navigate(ClientAuthPaths.signInWith());
      final second = navigate(ClientAuthPaths.signInWith());

      expect(await first, isTrue);
      expect(await second, isFalse);
    });

    test('a push that was refused or failed is forgotten after the '
        'frame', () async {
      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
      // The route never reached the stack.
      openRoutes.clear();
      expect(await navigate(ClientAuthPaths.signInWith()), isFalse);

      await frame();

      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
    });

    test('a later step opened by path is refused, for a guest too', () async {
      for (final path in [
        '${ClientAuthPaths.signIn}/code',
        '${ClientAuthPaths.signUp}/birth-date',
        '${ClientAuthPaths.signUp}/stop',
        '${ClientAuthPaths.signUp}/profile',
      ]) {
        expect(await navigate(path), isFalse, reason: path);
      }
      expect(openRoutes, isEmpty);
    });

    test(
      'is refused for a signed-in user whose session is intact (D6)',
      () async {
        signedIn = true;

        expect(await navigate(ClientAuthPaths.signInWith()), isFalse);
        expect(await navigate(ClientAuthPaths.signUp), isFalse);
      },
    );

    test('opens for a signed-in user whose session ended', () async {
      signedIn = true;
      sessionEnded = true;

      expect(await navigate(ClientAuthPaths.signInWith()), isTrue);
      await frame();
      expect(await navigate(ClientAuthPaths.signUp), isTrue);
      expect(openRoutes, [RegistrationRoute.name]);
    });

    test(
      'the session end is checked before the account status (G1, R4)',
      () async {
        signedIn = true;
        sessionEnded = true;
        for (final status in [UserStatus.suspended, UserStatus.banned]) {
          statusOf = status;
          openRoutes.clear();
          await frame();

          expect(
            await navigate(ClientAuthPaths.signInWith()),
            isTrue,
            reason: status.name,
          );
        }
      },
    );

    test(
      'a restricted account whose session is intact cannot open it',
      () async {
        signedIn = true;
        statusOf = UserStatus.suspended;

        expect(await navigate(ClientAuthPaths.signInWith()), isFalse);
      },
    );
  });

  group('the deletion notice', () {
    test('opens for a guest and removes the flows', () async {
      openRoutes.addAll([AuthWrapperRoute.name, RegistrationRoute.name]);

      final proceeds = await navigate(
        ClientProfilePaths.deletionNoticeDue(
          dueOn: DateTime.utc(2026, 12, 31).toIso8601String(),
        ),
      );

      expect(proceeds, isTrue);
      expect(openRoutes, [DeletionNoticeRoute.name]);
    });

    test('is refused while a user is signed in, who keeps the flows', () async {
      signedIn = true;
      openRoutes.add(AuthWrapperRoute.name);

      final proceeds = await navigate(ClientProfilePaths.deletionNoticeDue());

      expect(proceeds, isFalse);
      expect(openRoutes, [AuthWrapperRoute.name]);
      expectNothingPushed();
    });
  });

  group('a guest', () {
    test('opens the event page', () async {
      expect(await navigate(ClientEventsPaths.eventPageOf('e1')), isTrue);
      expectNothingPushed();
    });

    test('meets the registration wall on a profile', () async {
      final proceeds = await navigate(ClientProfilePaths.publicProfileOf('u1'));

      expect(proceeds, isFalse);
      expect(pushedPath(), ClientProfilePaths.profileWallOf('u1'));
      verifyNever(() => stackRouter.removeWhere(any()));
    });

    test('meets the registration wall on a request', () async {
      final proceeds = await navigate(ClientProfilePaths.requestDetailOf('r1'));

      expect(proceeds, isFalse);
      expect(pushedPath(), ClientProfilePaths.requestWallOf('r1'));
    });

    test('reports through the complaint channel, query kept', () async {
      final proceeds = await navigate(
        ClientSafetyPaths.reportOf(
          kind: ReportTargetKind.event.name,
          targetId: 'e1',
          subject: 'Loud party',
          authorId: 'u2',
          authorName: 'Aigul',
        ),
      );

      expect(proceeds, isFalse);
      expect(
        pushedPath(),
        ClientSafetyPaths.guestComplaintOf(
          kind: ReportTargetKind.event.name,
          targetId: 'e1',
          subject: 'Loud party',
          authorId: 'u2',
          authorName: 'Aigul',
        ),
      );
    });

    test('a report without a kind is a platform complaint', () async {
      await navigate(ClientSafetyPaths.reportForm);

      expect(
        pushedPath(),
        ClientSafetyPaths.guestComplaintOf(
          kind: ReportTargetKind.platform.name,
        ),
      );
    });

    test('is signed in first for the chat, with the pending action', () async {
      final proceeds = await navigate(ClientChatsPaths.chatOf('e1'));

      expect(proceeds, isFalse);
      final action =
          verify(() => writer.write(captureAny())).captured.single
              as PendingAction;
      expect(action.type, PendingAction.openChatType);
      expect(action.eventId, 'e1');
      // The action was written before the sign-in flow was pushed.
      expect(log, ['write:false']);
      expectSignInPushed();
    });

    test('is signed in first for the event form, with the action', () async {
      final proceeds = await navigate(ClientEventsPaths.createEvent());

      expect(proceeds, isFalse);
      final action =
          verify(() => writer.write(captureAny())).captured.single
              as PendingAction;
      expect(action.type, PendingAction.createEventType);
      expect(log, ['write:false']);
      expectSignInPushed();
    });

    test('the event form with a duplicate also needs sign-in', () async {
      expect(
        await navigate(ClientEventsPaths.duplicateEvent('e1')),
        isFalse,
      );
      expectSignInPushed();
    });

    test('is signed in first to block, with no pending action', () async {
      final proceeds = await navigate(
        ClientSafetyPaths.blockOf(userId: 'u2', name: 'Aigul'),
      );

      expect(proceeds, isFalse);
      verifyNever(() => writer.write(any()));
      expectSignInPushed();
    });

    test('cannot open the scanner', () async {
      final proceeds = await navigate(ClientAttendancePaths.scannerOf('e1'));

      expect(proceeds, isFalse);
      verifyNever(() => writer.write(any()));
      expectNothingPushed();
    });

    test('the sign-in drops a registration in progress', () async {
      openRoutes.add(RegistrationRoute.name);

      await navigate(ClientChatsPaths.chatOf('e1'));
      // The push the guard made reaches the guard again, as it does in the
      // router.
      expect(await navigate(pushed.single), isTrue);

      expect(openRoutes, [AuthWrapperRoute.name]);
    });

    test('the private invitation and the walls pass untouched (BRQ-01 R1, '
        'BRQ-07 A2)', () async {
      for (final path in [
        ClientEventsPaths.privateInviteOf('tok'),
        ClientProfilePaths.profileWallOf('u1'),
        ClientProfilePaths.requestWallOf('r1'),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      expectNothingPushed();
      verifyNever(() => writer.write(any()));
    });

    test(
      'any other page is closed and opens the sign-in (BRQ-01 R1)',
      () async {
        for (final path in [
          ClientAttendancePaths.eventQrOf('e1'),
          ClientAttendancePaths.checkOffOf('e1'),
          ClientEventsPaths.privateLinkOf('e1'),
          ClientEventsPaths.inviteUsersOf('e1'),
          ClientSafetyPaths.appealOf('a1'),
          ClientSafetyPaths.reportCaseOf('c1'),
          ClientSafetyPaths.decisionOf('d1'),
          ClientSafetyPaths.automatedDecisionOf('d1'),
        ]) {
          pushed.clear();
          expect(await navigate(path), isFalse, reason: path);
          expectSignInPushed();
        }
        verifyNever(() => writer.write(any()));
      },
    );

    test('the account pages resume on the Profile tab (BRQ-01 S11)', () async {
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
        ClientProfilePaths.devices,
        ClientProfilePaths.commercial,
        ClientSafetyPaths.blockedUsers,
        ClientNotificationsPaths.settings,
      ]) {
        pushed.clear();
        clearInteractions(writer);
        expect(await navigate(path), isFalse, reason: path);
        verify(
          () =>
              writer.write(const PendingDestination.tab(ClientMainTab.profile)),
        ).called(1);
        expectSignInPushed();
      }
    });
  });

  group('the phone verification', () {
    test('is refused for a guest', () async {
      expect(await navigate(ClientAuthPaths.phoneVerification), isFalse);
      expectNothingPushed();
    });

    test('is refused for a user whose phone is verified', () async {
      signedIn = true;
      phoneVerified = true;

      expect(await navigate(ClientAuthPaths.phoneVerification), isFalse);
    });

    test('opens for a signed-in user whose phone is not verified', () async {
      signedIn = true;

      expect(await navigate(ClientAuthPaths.phoneVerification), isTrue);
    });
  });

  group('a signed-in user', () {
    setUp(() => signedIn = true);

    test('opens a profile and drops the wall under it', () async {
      final proceeds = await navigate(ClientProfilePaths.publicProfileOf('u1'));

      expect(proceeds, isTrue);
      expectNothingPushed();
      final predicate =
          verify(() => stackRouter.removeWhere(captureAny())).captured.single
              as bool Function(RouteData<dynamic>);
      expect(predicate(_routeNamed(ProfileWallRoute.name)), isTrue);
      expect(predicate(_routeNamed(RequestWallRoute.name)), isFalse);
      expect(predicate(_routeNamed(PublicProfileRoute.name)), isFalse);
    });

    test('opens a request and drops the wall under it', () async {
      expect(await navigate(ClientProfilePaths.requestDetailOf('r1')), isTrue);
      final predicate =
          verify(() => stackRouter.removeWhere(captureAny())).captured.single
              as bool Function(RouteData<dynamic>);
      expect(predicate(_routeNamed(RequestWallRoute.name)), isTrue);
      expect(predicate(_routeNamed(ProfileWallRoute.name)), isFalse);
      expectNothingPushed();
    });

    test('opens the report form', () async {
      final proceeds = await navigate(
        ClientSafetyPaths.reportOf(kind: ReportTargetKind.event.name),
      );

      expect(proceeds, isTrue);
      expectNothingPushed();
    });

    test('opens the account pages and the walls are refused', () async {
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
        ClientProfilePaths.devices,
        ClientProfilePaths.commercial,
        ClientSafetyPaths.blockedUsers,
        ClientAttendancePaths.eventQrOf('e1'),
        ClientSafetyPaths.appealOf('a1'),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      for (final path in [
        ClientProfilePaths.profileWallOf('u1'),
        ClientProfilePaths.requestWallOf('r1'),
      ]) {
        expect(await navigate(path), isFalse, reason: path);
      }
      verifyNever(() => writer.write(any()));
      expectNothingPushed();
    });

    test('opens the chat, the event form, block and the scanner', () async {
      for (final path in [
        ClientChatsPaths.chatOf('e1'),
        ClientEventsPaths.createEvent(),
        ClientSafetyPaths.blockOf(userId: 'u2', name: 'Aigul'),
        ClientAttendancePaths.scannerOf('e1'),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      verifyNever(() => writer.write(any()));
      expectNothingPushed();
    });
  });
}
