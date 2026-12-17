// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_plans/src/common/plans/data/api/plans_api.dart' as api;
import 'package:client_plans/src/features/my_events/data/datasources/plans_remote_data_source.dart';
import 'package:client_test_support/src/client_plans/fake_plan_item.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/plans` (`plans_list_my_events`, BRQ-08 S1): the signed-in
/// viewer's upcoming and past lists as a test seeds them (the server decides
/// what is listed; this fake returns what it holds, in the given order). A
/// guest gets `401` (BRQ-08 A1).
class FakePlansRemoteDataSource implements PlansRemoteDataSource {
  FakePlansRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'plans.list_my_events';

  final Map<String, List<FakePlanItem>> _sections = {};

  /// The `section` of every request, in order.
  final List<String> requestedSections = [];

  /// Sets the list of [section] (`upcoming` or `past`).
  void seed(String section, List<FakePlanItem> items) =>
      _sections[section] = [...items];

  @override
  Future<api.PlanItemPageResponse> listMyEvents(String section) async {
    requestedSections.add(section);
    await FakeCallControl.instance.enter(listOp);
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/plans',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    final items = _sections[section] ?? const <FakePlanItem>[];
    return api.PlanItemPageResponse(
      items: [for (final item in items) item.toApi()],
      pagination: api.PaginationMeta(
        page: 1,
        limit: 100,
        totalItems: items.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }
}
