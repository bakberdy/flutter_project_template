// The loading-button rule on every action of the devices screen: the button
// that started the request alone shows the loading state, a second tap sends
// nothing, nothing else spins (the design rules, "progress of an action").
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/sessions/presentation/widgets/session_list_item.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _member = ClientViewer.signedIn();

final _routes = <AutoRoute>[
  AutoRoute(page: SessionsRoute.page, path: '/devices'),
];

const _fail = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

Future<ClientProfileLocalizations> _pump(WidgetTester tester) async {
  final env = await ClientFakeEnvironment.create(viewer: _member);
  addTearDown(env.dispose);
  await pumpClientRoutes(tester, routes: _routes, path: '/devices');
  return loadProfileL10n(const Locale('en'));
}

/// Opens the swipe action of the row at [index] and taps it: the
/// confirmation sheet opens.
Future<void> _openRowRevoke(
  WidgetTester tester,
  int index,
  ClientProfileLocalizations l10n,
) async {
  final row = find.byType(SessionListItem).at(index);
  await tester.drag(row, const Offset(-300, 0));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(
    find.descendant(of: row, matching: find.text(l10n.revokeSession)).first,
  );
  await settleClient(tester);
}

void main() {
  group('Retry of the load state', () {
    for (final failWith in [null, _fail]) {
      testWidgets('a retry that ${failWith == null ? 'succeeds' : 'fails'}', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: _member);
        addTearDown(env.dispose);
        FakeCallControl.instance.failNext(
          SampleSessionsRemoteDataSource.listOp,
        );
        await pumpClientRoutes(tester, routes: _routes, path: '/devices');
        final l10n = await loadProfileL10n(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(DsButton, l10n.sessionsRetry),
          operation: SampleSessionsRemoteDataSource.listOp,
          failWith: failWith,
        );
      });
    }
  });

  group('the confirm button of "Revoke" on another device', () {
    for (final failWith in [null, _fail]) {
      testWidgets('a revoke that ${failWith == null ? 'succeeds' : 'fails'}', (
        tester,
      ) async {
        final l10n = await _pump(tester);
        await _openRowRevoke(tester, 1, l10n);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(DsButton, l10n.revokeSession),
          operation: SampleSessionsRemoteDataSource.revokeOp,
          failWith: failWith,
        );
      });
    }
  });

  group('the confirm button of "Sign out of this device"', () {
    for (final failWith in [null, _fail]) {
      testWidgets('a revoke that ${failWith == null ? 'succeeds' : 'fails'}', (
        tester,
      ) async {
        final l10n = await _pump(tester);
        await _openRowRevoke(tester, 0, l10n);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(DsButton, l10n.accountSignOut),
          operation: SampleSessionsRemoteDataSource.revokeOp,
          failWith: failWith,
        );
      });
    }
  });

  group('the confirm button of "Sign out all other devices"', () {
    for (final failWith in [null, _fail]) {
      testWidgets('a revoke that ${failWith == null ? 'succeeds' : 'fails'}', (
        tester,
      ) async {
        final l10n = await _pump(tester);
        await tester.tap(find.byType(DsListAction));
        await settleClient(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(DsButton, l10n.revokeOthers),
          operation: SampleSessionsRemoteDataSource.revokeOp,
          failWith: failWith,
        );
      });
    }
  });
}
