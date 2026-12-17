// UI matrix of the devices and sessions screen (BRQ-01 A19, Story 102.6),
// on the real screen, bloc, use cases and repository; only the remote data
// source is a fake.
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/sessions/presentation/widgets/session_list_item.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
const _suspended = ClientViewer.suspended(reason: 'Spam');
const _banned = ClientViewer.banned(reason: 'Fraud');
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

/// A restricted session keeps these operations (`x-allow-restricted-session`
/// of the contract); a pending or finished deletion has no session at all.
final _withSession = {_member, _unverifiedPhone, _suspended, _banned};
final _allViewers = [
  _guest,
  _member,
  _unverifiedPhone,
  _suspended,
  _banned,
  _deletionPending,
  _deleted,
];

final _routes = <AutoRoute>[
  AutoRoute(page: SessionsRoute.page, path: '/devices'),
];

final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the list of devices',
    brq: 'BRQ-01 A19, spec-102-6 (a live session lists its devices)',
    when: _withSession,
    finder: () => find.byType(SessionListItem),
  ),
  ShownWhen(
    'the sign out of all other devices action',
    brq: 'spec-102-6 "Sign out all other devices"',
    when: _withSession,
    finder: () => find.byType(DsListAction),
  ),
  ShownWhen(
    'the load-failed state with Retry',
    brq:
        'spec-102-6 (offline / error: answer state with Retry; no session: '
        'nothing to show)',
    when: {_guest, _deletionPending, _deleted},
    finder: () => find.byType(DsAnswerPage),
  ),
];

Finder _rows() => find.byType(SessionListItem);

Finder _revokeOthersAction() => find.byType(DsListAction);

/// The swipe action "Revoke" of the row at [index].
Finder _rowRevoke(int index, ClientProfileLocalizations l10n) => find
    .descendant(of: _rows().at(index), matching: find.text(l10n.revokeSession))
    .first;

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  ClientViewer viewer, {
  Locale locale = const Locale('en'),
  void Function(FakeSessionsRemoteDataSource fake)? seed,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  seed?.call(sl<FakeSessionsRemoteDataSource>());
  return pumpClientRoutes(
    tester,
    routes: _routes,
    path: '/devices',
    locale: locale,
  );
}

void main() {
  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _allViewers) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await _pump(tester, viewer, locale: locale);
          expectShownWhen(_matrix, viewer);
        });
      }
    }

    testWidgets('a guest sees no device of anybody', (tester) async {
      await _pump(tester, _guest);
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(_rows(), findsNothing);
      expect(
        find.text(l10n.sessionsThisDevice, findRichText: true),
        findsNothing,
      );
      expect(find.text(l10n.revokeOthers), findsNothing);
    });
  });

  group('what the list shows', () {
    testWidgets('this device is marked, the others are listed, no ids shown', (
      tester,
    ) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(_rows(), findsNWidgets(3));
      expect(find.textContaining(l10n.sessionsThisDevice), findsOneWidget);
      expect(find.textContaining('Pixel 9'), findsOneWidget);
      expect(find.textContaining(l10n.sessionsPlatformIos), findsOneWidget);
      expect(find.textContaining(l10n.sessionsPlatformWeb), findsOneWidget);
      expect(find.textContaining('other-1'), findsNothing);
    });

    testWidgets('the others are listed most recently active first', (
      tester,
    ) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      final keys = [
        for (final row in tester.widgetList<SessionListItem>(_rows()))
          (row.key as ValueKey<String>?)?.value,
      ];
      expect(keys, ['this', 'other-2', 'other-1']);
      expect(l10n.sessionsThisDevice, isNotEmpty);
    });

    testWidgets('only this device: the empty state and the action is off', (
      tester,
    ) async {
      await _pump(
        tester,
        _member,
        seed: (fake) => fake.seed([fake.session(id: 'this', current: true)]),
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.sessionsOthersEmptyTitle), findsOneWidget);
      expect(_rows(), findsOneWidget);
      expect(
        tester.widget<DsListAction>(_revokeOthersAction()).onPressed,
        isNull,
      );
    });

    testWidgets('with other devices the action is on', (tester) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.sessionsOthersEmptyTitle), findsNothing);
      expect(
        tester.widget<DsListAction>(_revokeOthersAction()).onPressed,
        isNotNull,
      );
    });
  });

  group('revoking one device', () {
    testWidgets('confirm revokes it and the row disappears', (tester) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await tester.drag(_rows().at(1), const Offset(-300, 0));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(_rowRevoke(1, l10n));
      await settleClient(tester);
      expect(find.text(l10n.revokeSessionDialogTitle), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(FakeSessionsRemoteDataSource.revokeOp),
        0,
      );
      await tester.tap(find.widgetWithText(DsButton, l10n.revokeSession));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeSessionsRemoteDataSource.revokeOp),
        1,
      );
      expect(_rows(), findsNWidgets(2));
      expect(sl<FakeSessionsRemoteDataSource>().sessions.map((s) => s.id), [
        'this',
        'other-1',
      ]);
    });

    testWidgets('cancel changes nothing and sends nothing', (tester) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await tester.drag(_rows().at(1), const Offset(-300, 0));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(_rowRevoke(1, l10n));
      await settleClient(tester);
      await tester.tap(find.widgetWithText(DsButton, l10n.dismiss));
      await settleClient(tester);
      expect(find.text(l10n.revokeSessionDialogTitle), findsNothing);
      expect(
        FakeCallControl.instance.calls(FakeSessionsRemoteDataSource.revokeOp),
        0,
      );
      expect(_rows(), findsNWidgets(3));
      expect(sl<FakeSessionsRemoteDataSource>().sessions, hasLength(3));
    });

    testWidgets('a failed revoke keeps the row', (tester) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeSessionsRemoteDataSource.revokeOp,
      );
      await tester.drag(_rows().at(1), const Offset(-300, 0));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(_rowRevoke(1, l10n));
      await settleClient(tester);
      await tester.tap(find.widgetWithText(DsButton, l10n.revokeSession));
      await settleClient(tester);
      expect(_rows(), findsNWidgets(3));
      expect(sl<FakeSessionsRemoteDataSource>().sessions, hasLength(3));
    });

    testWidgets(
      'this device: the Dialog says so, then the user is signed out',
      (
        tester,
      ) async {
        final shell = await _pump(tester, _member);
        final l10n = await loadProfileL10n(const Locale('en'));
        await tester.drag(_rows().at(0), const Offset(-300, 0));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(_rowRevoke(0, l10n));
        await settleClient(tester);
        expect(find.text(l10n.revokeCurrentDialogTitle), findsOneWidget);
        expect(shell.signOutRequested, isFalse);
        await tester.tap(
          find.widgetWithText(DsButton, l10n.profileEditLogout),
        );
        await settleClient(tester);
        expect(shell.signOutRequested, isTrue);
      },
    );
  });

  group('signing out all other devices', () {
    testWidgets('confirm revokes every other one, this device stays', (
      tester,
    ) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await tester.tap(_revokeOthersAction());
      await settleClient(tester);
      expect(find.text(l10n.revokeOthersDialogTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(DsButton, l10n.revokeOthers));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeSessionsRemoteDataSource.revokeOp),
        2,
      );
      expect(sl<FakeSessionsRemoteDataSource>().sessions.map((s) => s.id), [
        'this',
      ]);
      expect(find.text(l10n.sessionsOthersEmptyTitle), findsOneWidget);
      expect(_rows(), findsOneWidget);
    });

    testWidgets('cancel changes nothing', (tester) async {
      await _pump(tester, _member);
      final l10n = await loadProfileL10n(const Locale('en'));
      await tester.tap(_revokeOthersAction());
      await settleClient(tester);
      await tester.tap(find.widgetWithText(DsButton, l10n.dismiss));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeSessionsRemoteDataSource.revokeOp),
        0,
      );
      expect(_rows(), findsNWidgets(3));
    });
  });

  group('load states', () {
    testWidgets('offline: the state with Retry and no list', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNextOffline(
        FakeSessionsRemoteDataSource.listOp,
      );
      await pumpClientRoutes(tester, routes: _routes, path: '/devices');
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.sessionsOfflineTitle), findsOneWidget);
      expect(find.text(l10n.sessionsRetry), findsOneWidget);
      expect(_rows(), findsNothing);
    });

    testWidgets('a server error: the error state with Retry', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakeSessionsRemoteDataSource.listOp);
      await pumpClientRoutes(tester, routes: _routes, path: '/devices');
      final l10n = await loadProfileL10n(const Locale('en'));
      expect(find.text(l10n.sessionsErrorTitle), findsOneWidget);
      expect(_rows(), findsNothing);
    });

    testWidgets('first load shows the loading state', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.hold(FakeSessionsRemoteDataSource.listOp);
      await pumpClientRoutes(tester, routes: _routes, path: '/devices');
      expect(find.byType(DsAnswerPage), findsOneWidget);
      expect(_rows(), findsNothing);
      FakeCallControl.instance.release(FakeSessionsRemoteDataSource.listOp);
      await settleClient(tester);
      expect(_rows(), findsNWidgets(3));
    });
  });

  group('layout', () {
    testClientLayouts('devices with long labels', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      final fake = sl<FakeSessionsRemoteDataSource>();
      fake.seed([
        fake.session(
          id: 'this',
          current: true,
          label: 'Samsung Galaxy S24 Ultra of Aigerim Nurlanbekkyzy',
          appVersion: '1.4.0-beta.12+4021',
        ),
        fake.session(id: 'o1', label: 'Очень длинное название устройства'),
        fake.session(id: 'o2', label: 'Өте ұзын құрылғы атауы Алматы'),
      ]);
      await layout.pump(tester, routes: _routes, path: '/devices');
      expect(_rows(), findsNWidgets(3));
    });
  });
}
