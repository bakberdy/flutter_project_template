import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/src/core/sample/sample_api_error_interpreter.dart';
import 'package:client_test_support/src/core/sample/sample_session_refresher.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockWatchUser extends Mock implements WatchCurrentUserUseCase {}

class _MockRefreshUser extends Mock implements RefreshCurrentUserUseCase {}

class _MockHolder extends Mock implements AccountRestrictionHolder {}

void main() {
  late _MockWatchUser watchUser;
  late _MockRefreshUser refreshUser;
  late _MockHolder holder;
  late List<String> opened;
  late int flowsClosed;
  late AccountStateCoordinator coordinator;
  late CurrentUserState userState;
  late StreamController<CurrentUserState> userStates;

  User userWith({
    UserStatus status = UserStatus.active,
    AccountRestriction? restriction,
  }) => User(
    id: 'user-1',
    email: '',
    status: status,
    isVerified: true,
    createdAt: DateTime.utc(2026),
    restriction: restriction,
  );

  setUpAll(() {
    registerFallbackValue(const AccountRestriction(status: UserStatus.banned));
  });

  setUp(() {
    watchUser = _MockWatchUser();
    refreshUser = _MockRefreshUser();
    when(() => refreshUser()).thenAnswer((_) async {});
    holder = _MockHolder();
    opened = [];
    flowsClosed = 0;
    userState = CurrentUserState(
      user: userWith(),
      status: const StateStatus.success(),
    );
    userStates = StreamController<CurrentUserState>.broadcast();
    when(() => watchUser.current).thenAnswer((_) => userState);
    when(() => watchUser()).thenAnswer((_) => userStates.stream);
    coordinator = AccountStateCoordinator(
      watchUser: watchUser,
      refreshUser: refreshUser,
      holdRestriction: HoldAccountRestrictionUseCase(holder, watchUser),
      restrictionHolder: holder,
      openPath: opened.add,
      closeFlows: () => flowsClosed++,
    );
  });

  tearDown(() async {
    coordinator.dispose();
    await userStates.close();
  });

  final suspended = AccountRestriction(
    status: UserStatus.suspended,
    reason: 'Spam',
    blockedUntil: DateTime.utc(2026, 12, 12),
  );

  AccountRestrictionReport report({required bool blockedOperation}) =>
      AccountRestrictionReport(
        banned: false,
        blockedUntil: DateTime.utc(2026, 12, 12),
        statusReason: 'Spam',
        blockedOperation: blockedOperation,
      );

  test('a refused operation keeps the details and refreshes the user', () {
    coordinator.handle(report(blockedOperation: true));

    verify(() => holder.hold(suspended)).called(1);
    verify(() => refreshUser()).called(1);
  });

  test('a restricted refresh refreshes a shown user', () {
    coordinator.handle(report(blockedOperation: false));

    verify(() => holder.hold(suspended)).called(1);
    verify(() => refreshUser()).called(1);
  });

  test('a restricted refresh during a load leaves the load alone', () {
    userState = CurrentUserState(
      user: userWith(),
      status: const StateStatus.loading(),
    );

    coordinator.handle(report(blockedOperation: false));

    verify(() => holder.hold(suspended)).called(1);
    verifyNever(() => refreshUser());
  });

  test('a user that already shows the restriction is not refreshed', () {
    userState = CurrentUserState(
      user: userWith(status: UserStatus.suspended, restriction: suspended),
      status: const StateStatus.success(),
    );

    coordinator.handle(report(blockedOperation: true));

    verifyNever(() => refreshUser());
  });

  test('a ban is reported as a ban', () {
    coordinator.handle(
      const AccountRestrictionReport(banned: true, blockedOperation: true),
    );

    verify(
      () => holder.hold(const AccountRestriction(status: UserStatus.banned)),
    ).called(1);
  });

  const settledGuest = CurrentUserState(status: StateStatus.success());

  test('a pending deletion closes the flows and refreshes the user', () {
    coordinator.handle(
      AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 27)),
    );

    expect(flowsClosed, 1, reason: 'the flows are removed from the stack');
    verify(() => refreshUser()).called(1);
  });

  test('a pending deletion opens the notice once the user has settled as a '
      'guest, and once only', () async {
    coordinator.handle(
      AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 27)),
    );
    // The session is still loading: no notice yet.
    userStates.add(
      CurrentUserState(user: userWith(), status: const StateStatus.loading()),
    );
    await pumpEventQueue();
    expect(opened, isEmpty);

    userStates.add(settledGuest);
    await pumpEventQueue();
    userStates.add(settledGuest);
    await pumpEventQueue();

    expect(opened, [
      ClientProfilePaths.deletionNoticeDue(
        dueOn: DateTime(2026, 12, 27).toIso8601String(),
      ),
    ]);
  });

  test(
    'a pending deletion without a date opens the notice without one',
    () async {
      coordinator.handle(const AccountDeletionPendingReport());
      userStates.add(settledGuest);
      await pumpEventQueue();

      expect(opened, [ClientProfilePaths.deletionNoticeDue()]);
    },
  );

  test('a pending deletion opens no notice while a user is signed in; an '
      'older load that still ends with the user does not lose it', () async {
    coordinator.handle(
      AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 27)),
    );
    userStates.add(
      CurrentUserState(user: userWith(), status: const StateStatus.success()),
    );
    await pumpEventQueue();
    expect(opened, isEmpty);

    userStates.add(settledGuest);
    await pumpEventQueue();

    expect(opened, [
      ClientProfilePaths.deletionNoticeDue(
        dueOn: DateTime(2026, 12, 27).toIso8601String(),
      ),
    ]);
  });

  test('two reports open one notice', () async {
    coordinator
      ..handle(AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 27)))
      ..handle(AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 28)));
    userStates.add(settledGuest);
    await pumpEventQueue();

    expect(opened, [
      ClientProfilePaths.deletionNoticeDue(
        dueOn: DateTime(2026, 12, 28).toIso8601String(),
      ),
    ]);
  });

  test('a disposed coordinator opens nothing', () async {
    coordinator
      ..handle(const AccountDeletionPendingReport())
      ..dispose();
    userStates.add(settledGuest);
    await pumpEventQueue();

    expect(opened, isEmpty);
  });

  test('parallel reports share one refresh until it settles', () async {
    for (var i = 0; i < 5; i++) {
      coordinator.handle(report(blockedOperation: true));
    }

    verify(() => refreshUser()).called(1);

    userStates
      ..add(const CurrentUserState(status: StateStatus.loading()))
      ..add(const CurrentUserState(status: StateStatus.success()));
    await pumpEventQueue();

    coordinator.handle(report(blockedOperation: true));
    verify(() => refreshUser()).called(1);
  });

  test('a pending deletion forgets a held restriction', () {
    coordinator.handle(const AccountDeletionPendingReport());

    verify(holder.clear).called(1);
  });

  test('a bound coordinator receives reports of a real factory until '
      'disposed', () async {
    final tokens = _MockTokenStorage();
    when(tokens.getAccessToken).thenAnswer((_) async => 'access');
    when(tokens.getRefreshToken).thenAnswer((_) async => 'refresh');
    when(tokens.containsRefreshToken).thenAnswer((_) async => true);
    final factory = ApiClientFactory(
      tokenStorage: tokens,
      talker: Talker(),
      refresher: SampleSessionRefresher(),
      errors: const SampleApiErrorInterpreter(),
    );
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await request.drain<void>();
      request.response
        ..statusCode = 403
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'message': 'Suspended',
            'code': 403,
            'details': {
              'statusCode': 403,
              'errorCode': 'ACCOUNT_SUSPENDED',
              'statusReason': 'Spam',
            },
          }),
        );
      await request.response.close();
    });
    final client = factory.createProtected(
      config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    Future<void> call() async {
      try {
        await client.get<void>('/items');
      } on Object {
        // The failure itself is not under test.
      }
    }

    coordinator.bind(factory);
    await call();
    verify(
      () => holder.hold(
        const AccountRestriction(status: UserStatus.suspended, reason: 'Spam'),
      ),
    ).called(1);

    coordinator.dispose();
    await call();
    verifyNever(() => holder.hold(any()));
  });
}

class _MockTokenStorage extends Mock implements TokenStorage {}
