// Checks the shared package itself (`packages/client_test_support`) on the
// small notification settings route: how each viewer reaches the real
// current user, what the shell double records and answers, and that nothing
// reaches the network. Module tests do not copy this file.
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  Future<(ClientFakeEnvironment, ClientTestRouter)> start(
    WidgetTester tester,
    ClientViewer viewer,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    final shell = await pumpClientRoutes(
      tester,
      routes: clientNotificationsRoutes,
      path: ClientNotificationsPaths.settings,
    );
    return (env, shell);
  }

  group('the viewer reaches the real current user', () {
    testWidgets('a guest has no user', (tester) async {
      final (_, shell) = await start(tester, ClientViewer.guest);
      expect(shell.currentUser.user, isNull);
    });

    testWidgets('a signed-in viewer is an active verified user', (
      tester,
    ) async {
      final (_, shell) = await start(
        tester,
        const ClientViewer.signedIn(userId: 'u-7'),
      );
      final user = shell.currentUser.user;
      expect(user?.id, 'u-7');
      expect(user?.status, UserStatus.active);
      expect(user?.isVerified, isTrue);
    });

    testWidgets('a phone that is not verified', (tester) async {
      final (_, shell) = await start(
        tester,
        const ClientViewer.signedIn(phoneVerified: false),
      );
      expect(shell.currentUser.user?.isVerified, isFalse);
    });

    testWidgets('a suspended account carries its restriction', (tester) async {
      final until = DateTime.utc(2027, 1, 5);
      final (_, shell) = await start(
        tester,
        ClientViewer.suspended(
          reason: 'Spam',
          blockedUntil: until,
        ),
      );
      final user = shell.currentUser.user;
      expect(user?.status, UserStatus.suspended);
      expect(user?.restriction?.reason, 'Spam');
      expect(user?.restriction?.blockedUntil, until);
    });

    testWidgets('a banned, a deletion-pending and a deleted account', (
      tester,
    ) async {
      final (env, shell) = await start(tester, const ClientViewer.banned());
      expect(shell.currentUser.user?.status, UserStatus.banned);
      await env.setViewer(
        ClientViewer.deletionPending(dueOn: DateTime.utc(2027, 2)),
      );
      await shell.refreshViewer(tester);
      expect(shell.currentUser.user?.status, UserStatus.deletionRequested);
      await env.setViewer(const ClientViewer.deleted());
      await shell.refreshViewer(tester);
      expect(shell.currentUser.user?.status, UserStatus.deleted);
      await env.setViewer(ClientViewer.guest);
      await shell.refreshViewer(tester);
      expect(shell.currentUser.user, isNull);
    });
  });

  group('the log of the app', () {
    for (final logging in [false, true]) {
      test('is ${logging ? 'on' : 'off'} with logging: $logging', () async {
        final env = await ClientFakeEnvironment.create(logging: logging);
        addTearDown(env.dispose);
        expect(sl<Talker>().settings.enabled, logging);
      });
    }
  });

  group('the shell double', () {
    testWidgets('records a pushed path the routes do not contain', (
      tester,
    ) async {
      final (_, shell) = await start(tester, const ClientViewer.signedIn());
      await shell.root.pushPath('/event/e-1');
      await tester.pump();
      expect(shell.pushedPaths, ['/event/e-1']);
    });

    testWidgets('records the sign-in and the registration wall', (
      tester,
    ) async {
      final (_, shell) = await start(tester, ClientViewer.guest);
      await shell.root.pushPath(ClientAuthPaths.signInWith(mode: 'register'));
      await tester.pump();
      expect(shell.registrationRequested, isTrue);
      expect(shell.signInRequested, isFalse);
      await shell.root.pushPath(ClientAuthPaths.signInWith(mode: 'signIn'));
      await tester.pump();
      expect(shell.signInRequested, isTrue);
    });
  });
}
