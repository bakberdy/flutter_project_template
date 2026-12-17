import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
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

  void expectNothingPushed() => verifyNever(
    () => stackRouter.pushPath(any(), onFailure: any(named: 'onFailure')),
  );

  /// The guest was sent to `/sign-in` once, and nothing else was pushed.
  void expectSignInPushed() => expect(pushed, [ClientAuthPaths.signIn]);

  group('routes resolve', () {
    final cases = <String, String>{
      ClientAuthPaths.signInWith(): AuthWrapperRoute.name,
      ClientAuthPaths.signUp: RegistrationRoute.name,
      ClientProfilePaths.deletionNoticeDue(): DeletionNoticeRoute.name,
      ClientAuthPaths.phoneVerification: PhoneVerificationWrapperRoute.name,
      ClientPreferencesPaths.legalDocuments: LegalDocumentsRoute.name,
      ClientProfilePaths.dataExport: DataExportRoute.name,
      ClientProfilePaths.deleteAccount: DeleteAccountRoute.name,
      ClientProfilePaths.devices: SessionsRoute.name,
      ClientNotificationsPaths.settings: NotificationSettingsRoute.name,
    };
    for (final MapEntry(key: path, value: name) in cases.entries) {
      test('$path resolves to $name', () {
        expect(matchOf(path).name, name);
      });
    }
  });

  group('primitive arguments arrive intact', () {
    test('the document type and id reach the legal document route', () {
      final match = matchOf(
        ClientPreferencesPaths.legalDocumentOf(
          documentType: 'privacy_policy',
          documentId: 'd-1_x',
        ),
      );

      expect(match.name, LegalDocumentRoute.name);
      expect(match.params.getString('documentType'), 'privacy_policy');
      expect(match.params.getString('documentId'), 'd-1_x');
    });

    test('query values reach the delete-account route', () {
      final query = matchOf(
        ClientProfilePaths.deleteAccountFor(reason: 'a & b'),
      ).queryParams;

      expect(query.getString('reason'), 'a & b');
    });
  });

  group('the sign-in flow and the registration', () {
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
        '${ClientAuthPaths.signUp}/profile',
      ]) {
        expect(await navigate(path), isFalse, reason: path);
      }
      expect(openRoutes, isEmpty);
    });

    test(
      'is refused for a signed-in user whose session is intact',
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
      'the session end is checked before the account status',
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
    test('opens the legal documents', () async {
      for (final path in [
        ClientPreferencesPaths.legalDocuments,
        ClientPreferencesPaths.legalDocumentOf(
          documentType: 'privacy_policy',
          documentId: 'd1',
        ),
      ]) {
        expect(await navigate(path), isTrue, reason: path);
      }
      expectNothingPushed();
      verifyNever(() => writer.write(any()));
    });

    test('the sign-in drops a registration in progress', () async {
      openRoutes.add(RegistrationRoute.name);

      await navigate(ClientProfilePaths.devices);
      // The push the guard made reaches the guard again, as it does in the
      // router.
      expect(await navigate(pushed.single), isTrue);

      expect(openRoutes, [AuthWrapperRoute.name]);
    });

    test('the account pages resume on the Profile tab', () async {
      for (final path in [
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
        ClientProfilePaths.devices,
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
      // The intent was written before the sign-in flow was pushed.
      expect(log, everyElement('write:false'));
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

    test('opens the account pages and the legal documents', () async {
      for (final path in [
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
        ClientProfilePaths.devices,
        ClientNotificationsPaths.settings,
        ClientPreferencesPaths.legalDocuments,
      ]) {
        expect(await navigate(path), isTrue, reason: path);
        await frame();
      }
      verifyNever(() => writer.write(any()));
      expectNothingPushed();
    });
  });

  group('an account that is not active', () {
    setUp(() => signedIn = true);

    test('a suspended account opens only the legal documents', () async {
      statusOf = UserStatus.suspended;

      expect(await navigate(ClientPreferencesPaths.legalDocuments), isTrue);
      expect(await navigate(ClientProfilePaths.devices), isFalse);
    });

    test('a deletion-pending account opens nothing', () async {
      statusOf = UserStatus.deletionRequested;

      expect(await navigate(ClientPreferencesPaths.legalDocuments), isFalse);
      expect(await navigate(ClientProfilePaths.devices), isFalse);
    });
  });
}
