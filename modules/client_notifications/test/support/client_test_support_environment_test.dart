// Checks the shared package itself (`packages/client_test_support`) on the
// small notification settings route: how each viewer reaches the real
// `UserBloc`, what the shell double records and answers, and that nothing
// reaches the network. Module tests do not copy this file.
import 'package:client_notifications/client_notifications.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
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

  group('the viewer reaches the real UserBloc', () {
    testWidgets('a guest has no user', (tester) async {
      final (_, shell) = await start(tester, ClientViewer.guest);
      expect(shell.userBloc.state.user, isNull);
    });

    testWidgets('a signed-in viewer is an active verified user', (
      tester,
    ) async {
      final (_, shell) = await start(
        tester,
        const ClientViewer.signedIn(userId: 'u-7'),
      );
      final user = shell.userBloc.state.user;
      expect(user?.id, 'u-7');
      expect(user?.status, UserStatus.active);
      expect(user?.isVerified, isTrue);
    });

    testWidgets('a phone that is not verified', (tester) async {
      final (_, shell) = await start(
        tester,
        const ClientViewer.signedIn(phoneVerified: false),
      );
      expect(shell.userBloc.state.user?.isVerified, isFalse);
    });

    testWidgets('a suspended account carries its restriction', (tester) async {
      final until = DateTime.utc(2027, 1, 5);
      final (_, shell) = await start(
        tester,
        ClientViewer.suspended(
          reason: 'Spam',
          blockedUntil: until,
          appealCaseId: 'case-1',
        ),
      );
      final user = shell.userBloc.state.user;
      expect(user?.status, UserStatus.suspended);
      expect(user?.restriction?.reason, 'Spam');
      expect(user?.restriction?.blockedUntil, until);
      expect(user?.restriction?.appealCaseId, 'case-1');
    });

    testWidgets('a banned, a deletion-pending and a deleted account', (
      tester,
    ) async {
      final (env, shell) = await start(tester, const ClientViewer.banned());
      expect(shell.userBloc.state.user?.status, UserStatus.banned);
      await env.setViewer(
        ClientViewer.deletionPending(dueOn: DateTime.utc(2027, 2)),
      );
      await shell.refreshViewer(tester);
      expect(shell.userBloc.state.user?.status, UserStatus.deletionRequested);
      await env.setViewer(const ClientViewer.deleted());
      await shell.refreshViewer(tester);
      expect(shell.userBloc.state.user?.status, UserStatus.deleted);
      await env.setViewer(ClientViewer.guest);
      await shell.refreshViewer(tester);
      expect(shell.userBloc.state.user, isNull);
    });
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

    testWidgets('asks for the phone, then the risk acknowledgment', (
      tester,
    ) async {
      final (_, shell) = await start(
        tester,
        const ClientViewer.signedIn(
          phoneVerified: false,
          participantRiskAcknowledged: false,
        ),
      );
      final cleared = await shell.beforeFirstJoinGate.ensure(
        AcknowledgmentKind.participant,
      );
      expect(cleared.getOrElse(() => false), isTrue);
      expect(shell.phoneVerificationPrompts, 1);
      expect(shell.riskAcknowledgmentPrompts, [AcknowledgmentKind.participant]);
      // Both are given now: a second check asks nothing.
      await shell.beforeFirstJoinGate.ensure(AcknowledgmentKind.participant);
      expect(shell.phoneVerificationPrompts, 1);
      expect(shell.riskAcknowledgmentPrompts, hasLength(1));
    });

    testWidgets('a declined risk acknowledgment does not clear the check', (
      tester,
    ) async {
      final (_, shell) = await start(
        tester,
        const ClientViewer.signedIn(organizerRiskAcknowledged: false),
      );
      shell.riskAcknowledgmentAnswer = false;
      final cleared = await shell.beforeFirstJoinGate.ensure(
        AcknowledgmentKind.organizer,
      );
      expect(cleared.getOrElse(() => true), isFalse);
      expect(shell.riskAcknowledgmentPrompts, [AcknowledgmentKind.organizer]);
    });
  });

  group('the data layer', () {
    testWidgets('a data source without a fake answers offline at once', (
      tester,
    ) async {
      final (env, _) = await start(tester, const ClientViewer.signedIn());
      // Dio runs on real timers: leave the fake clock of the test.
      final result = await tester.runAsync(
        () =>
            sl<ApiClient>(instanceName: 'protectedApiClient')
                .get<Object?>('/v1/anything')
                .then<Object?>((_) => null)
                .onError((Object error, _) => error),
      );
      expect(result, isA<ApiException>());
      expect(env.apiRequestsWithoutFake, contains('GET /v1/anything'));
    });

    testWidgets('the catalog is seeded in three languages', (tester) async {
      await start(tester, ClientViewer.guest);
      final catalog = sl<CatalogRepository>();
      for (final (code, almaty) in [
        ('en', 'Almaty'),
        ('ru', 'Алматы'),
        ('kk', 'Алматы'),
      ]) {
        final cities = (await catalog.cities(languageCode: code)).getOrElse(
          () => const [],
        );
        expect(cities.first.name, almaty);
        expect(cities.first.isDefault, isTrue);
        final categories = (await catalog.categories(
          languageCode: code,
        )).getOrElse(() => const []);
        expect(categories, hasLength(8));
      }
    });

    testWidgets('failNextTimeout and failNextOffline map to their failures', (
      tester,
    ) async {
      await start(tester, const ClientViewer.signedIn());
      final calls = FakeCallControl.instance
        ..failNextTimeout(FakeNotificationSettingsRemoteDataSource.getOp)
        ..failNextOffline(FakeNotificationSettingsRemoteDataSource.getOp);
      final load = sl<LoadNotificationSettingsUseCase>();
      // The use case also reads a store whose fake does not exist yet (real
      // Dio, offline): run it on the real clock.
      final failures = await tester.runAsync(
        () async => [
          for (var i = 0; i < 2; i++)
            (await load(const NoParams()))
                .swap()
                .getOrElse(() => throw StateError('no failure')),
        ],
      );
      expect(failures?[0], isA<TimeoutFailure>());
      expect(failures?[1], isA<NoConnectionFailure>());
      // The screen asked once when it opened, the two loads above twice.
      expect(calls.calls(FakeNotificationSettingsRemoteDataSource.getOp), 3);
    });
  });
}
