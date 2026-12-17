// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/delete_account/data/api/exports.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_test_support/src/client_profile/account/fake_account_access.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `users_preview_account_deletion` and `users_request_account_deletion`
/// (BRQ-02 S5, R7, Story 102.7). The request records the reason it was sent
/// with in [requestedReasons]; the erasure date is [deletionDueOn] (the
/// latest date, 15 working days after the request).
class FakeAccountDeletionRemoteDataSource
    implements AccountDeletionRemoteDataSource {
  FakeAccountDeletionRemoteDataSource(this._session);

  final ClientViewerSession _session;

  static const previewOp = 'account_deletion.preview';
  static const requestOp = 'account_deletion.request';

  /// What deleting the account does, as the server counts it.
  int futureOrganizedEvents = 2;
  int notifiedParticipants = 5;
  int activeJoins = 3;
  int waitlistEntries = 1;

  /// The latest date of erasure the request answers with.
  DateTime deletionDueOn = DateTime.utc(2027, 1, 12);

  /// The reasons the requests were sent with, oldest first.
  final List<DeletionReason> requestedReasons = [];

  @override
  Future<UserDeletionPreviewResponse> preview() async {
    await FakeCallControl.instance.enter(previewOp);
    requireAccountSession(_session, path: '/v1/users/me/deletion-preview');
    return UserDeletionPreviewResponse(
      futureOrganizedEvents: futureOrganizedEvents,
      notifiedParticipants: notifiedParticipants,
      activeJoins: activeJoins,
      waitlistEntries: waitlistEntries,
      erasureWorkingDays: UserDeletionPreviewResponseErasureWorkingDays.field15,
    );
  }

  @override
  Future<UserDeletionResponse> request(DeletionReason reason) async {
    await FakeCallControl.instance.enter(requestOp);
    requireAccountSession(
      _session,
      path: '/v1/users/me/deletion',
      method: 'POST',
    );
    requestedReasons.add(reason);
    return UserDeletionResponse(
      status: AccountStatus.deletionRequested,
      requestedAt: _session.now().toUtc(),
      deletionDueOn: deletionDueOn.toIso8601String().substring(0, 10),
    );
  }
}
