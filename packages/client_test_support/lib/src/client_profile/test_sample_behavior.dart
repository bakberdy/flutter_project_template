// The sample classes live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:shared/shared.dart';

/// The switches of the sample data sources with the call control of the test
/// environment on top: a test holds, counts or fails an operation through
/// `FakeCallControl.instance` (the same helper the other modules' tests use)
/// and the sample's own switches (`delay`, `offline`, `failNext`, `hold`)
/// keep working.
///
/// The sample account follows the viewer of the test: when the viewer
/// changes (a test sets one, or a fake sign-in does), the next call takes that
/// viewer's id, status and phone into the account before it answers. What a
/// test seeded in the account is kept.
///
/// It also plays the one rule every real implementation has: an account
/// operation needs a live session. A guest has none, and neither has an
/// account whose deletion is pending or done, so their calls answer 401. A
/// suspended or banned account keeps a restricted session in which these
/// operations are allowed.
class TestSampleBehavior extends SampleBehavior {
  TestSampleBehavior(this._session, this._account);

  final ClientViewerSession _session;

  /// Resolved on the first call: the account state is registered with the
  /// module, after the fakes.
  final SampleAccountState Function() _account;
  ClientViewer? _synced;

  /// Makes the next call reset the sample account from the viewer, even when
  /// the viewer is the same object.
  void forgetViewer() => _synced = null;

  @override
  Future<void> enter(String operation) async {
    await FakeCallControl.instance.enter(operation);
    final viewer = _session.viewer;
    if (!identical(_synced, viewer)) {
      _synced = viewer;
      _account()
        ..userId = viewer.userId ?? SampleAccountState.initialUserId
        ..phoneVerified = viewer.phoneVerified
        ..deletionDueOn = viewer.deletionDueOn
        ..status = switch (viewer.status) {
          ClientAccountStatus.active => UserStatus.active,
          ClientAccountStatus.suspended => UserStatus.suspended,
          ClientAccountStatus.banned => UserStatus.banned,
          ClientAccountStatus.deletionPending => UserStatus.deletionRequested,
          ClientAccountStatus.deleted => UserStatus.deleted,
        };
    }
    final alive =
        viewer.isSignedIn &&
        viewer.status != ClientAccountStatus.deletionPending &&
        viewer.status != ClientAccountStatus.deleted;
    if (!alive && !operation.startsWith('user_profile.')) {
      throw fakeClientApiError(
        path: '/$operation',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    await super.enter(operation);
  }
}
