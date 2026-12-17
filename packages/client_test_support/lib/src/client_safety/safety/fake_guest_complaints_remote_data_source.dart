// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/features/reports/data/api/reports_api.dart';
import 'package:client_safety/src/features/reports/data/datasources/guest_complaints_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_safety_server.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The complaint channel of a guest (BRQ-11 A1, AC3): the categories of an
/// event or the app and the complaint. No sign-in is needed: both answer for
/// every viewer. The reply with the case number comes by e-mail; the
/// acknowledgment carries the number and the 20-day deadline (R2, R3).
class FakeGuestComplaintsRemoteDataSource
    implements GuestComplaintsRemoteDataSource {
  FakeGuestComplaintsRemoteDataSource(this._server);

  final FakeSafetyServer _server;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const categoriesOp = 'guest_complaints.categories';
  static const submitOp = 'guest_complaints.submit';

  @override
  Future<ReportCategoryPageResponse> categories(ReportTargetType type) async {
    await FakeCallControl.instance.enter(categoriesOp);
    final items = _server.categoriesOf(type);
    return ReportCategoryPageResponse(
      items: items,
      pagination: FakeSafetyServer.pageOf(items.length),
    );
  }

  @override
  Future<ReportGuestComplaintResponse> submit(
    ReportGuestComplaintRequest body,
  ) async {
    await FakeCallControl.instance.enter(submitOp);
    _server.guestComplaintsFiled.add(body);
    final created = _server.now;
    return ReportGuestComplaintResponse(
      caseNumber: _server.nextCaseNumber(),
      createdAt: created,
      dueAt: created.add(const Duration(days: 20)),
    );
  }
}
