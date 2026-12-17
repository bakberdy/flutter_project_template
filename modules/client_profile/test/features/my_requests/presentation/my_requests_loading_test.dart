// The loading-button rule on every action of My requests: the button that
// started the work alone shows the loading state, a second tap sends nothing,
// nothing else spins.
import 'dart:async';

import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _fail = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

/// What Cancel request waits for: the join request of the events module.
const _actionOp = FakeParticipationRemoteDataSource.cancelJoinRequestOp;

FakeRequest _request({
  List<({String kind, DateTime? availableUntil})> actions = const [],
}) => FakeRequest(
  eventId: 'e-1',
  id: 'r-1',
  type: 'join_request',
  status: 'under_review',
  statusDetail: 'pending',
  subjectLabel: 'Board games night',
  createdAt: DateTime.now(),
  actions: actions,
);

void main() {
  for (final failWith in [null, _fail]) {
    final outcome = failWith == null ? 'succeeds' : 'fails';

    testWidgets('Retry of the list, a retry that $outcome', (tester) async {
      final env = await ClientFakeEnvironment.create(
        viewer: const ClientViewer.signedIn(),
      );
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakeRequestsRemoteDataSource.listOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      final l10n = await loadProfileL10n(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, l10n.sessionsRetry),
        operation: FakeRequestsRemoteDataSource.listOp,
        failWith: failWith,
      );
    });

    testWidgets('Retry of the request, a retry that $outcome', (tester) async {
      final env = await ClientFakeEnvironment.create(
        viewer: const ClientViewer.signedIn(),
      );
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([_request()]);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      FakeCallControl.instance.failNext(FakeRequestsRemoteDataSource.detailOp);
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      final l10n = await loadProfileL10n(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(DsButton, l10n.sessionsRetry),
        operation: FakeRequestsRemoteDataSource.detailOp,
        failWith: failWith,
      );
    });

    testWidgets('the action of a request, an action that $outcome', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(
        viewer: const ClientViewer.signedIn(),
      );
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([
        _request(
          actions: [(kind: 'cancel_join_request', availableUntil: null)],
        ),
      ]);
      sl<FakeEventWorld>().seedEvent(relation: FakeEventRelation.pending);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      final l10n = await loadProfileL10n(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(
          DsButton,
          l10n.requestActionCancelRequest,
        ),
        operation: _actionOp,
        failWith: failWith,
      );
    });
  }
}
