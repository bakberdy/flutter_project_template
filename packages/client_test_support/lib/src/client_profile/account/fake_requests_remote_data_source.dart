// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/my_requests/data/api/exports.dart'
    as api;
import 'package:client_profile/src/features/my_requests/data/datasources/requests_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_account_access.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// One request of the user as the server holds it.
class FakeRequest {
  const FakeRequest({
    required this.id,
    required this.type,
    required this.status,
    required this.statusDetail,
    required this.subjectLabel,
    required this.createdAt,
    this.deadlineAt,
    this.reason,
    this.replyOutcome,
    this.actions = const [],
    this.timeline = const [],
    this.eventId,
    this.exportId,
    this.caseId,
    this.decisionId,
    this.targetType,
    this.categoryLabel,
  });

  final String id;

  /// `appeal`, `join_request`, `export`, `report`, `moderation_decision`; any
  /// other key plays a type a newer server adds.
  final String type;

  /// `under_review`, `approved`, `rejected`, `cancelled`, `done`.
  final String status;
  final String statusDetail;
  final String subjectLabel;

  /// The wire value of what a report is about (`message`, `user`, …).
  final String? targetType;

  /// The localized category of a report row.
  final String? categoryLabel;
  final DateTime createdAt;
  final DateTime? deadlineAt;
  final String? reason;
  final String? replyOutcome;

  /// The actions the server offers in this state: `(kind, availableUntil)`.
  final List<({String kind, DateTime? availableUntil})> actions;

  /// The status steps: `(statusDetail, occurredAt, note)`.
  final List<({String statusDetail, DateTime occurredAt, String? note})>
  timeline;

  /// The ids in the owning modules an action needs (`RequestRefs`).
  final String? eventId;
  final String? exportId;
  final String? caseId;
  final String? decisionId;
}

/// `requests_get_summary`, `requests_list_requests` and
/// `requests_get_request` (BRQ-02 S8, R13, Story 102.10). The list of the
/// chip Active holds the requests under review, Completed every other one
/// (the BRQ state rule); an unknown id is `REQUEST_NOT_FOUND` 404.
class FakeRequestsRemoteDataSource implements RequestsRemoteDataSource {
  FakeRequestsRemoteDataSource(this._session);

  final ClientViewerSession _session;

  static const summaryOp = 'requests.summary';
  static const listOp = 'requests.list';
  static const detailOp = 'requests.detail';

  List<FakeRequest> _requests = [];

  /// The requests the server holds, as seeded.
  List<FakeRequest> get requests => List.unmodifiable(_requests);

  /// Replaces the requests the server holds.
  // A method reads better than a setter at a call site that seeds.
  // ignore: use_setters_to_change_properties
  void seed(List<FakeRequest> requests) => _requests = requests;

  /// Adds one request.
  void add(FakeRequest request) => _requests = [..._requests, request];

  /// Removes a request (it no longer exists on the server).
  void remove(String id) => _requests = [
    for (final request in _requests)
      if (request.id != id) request,
  ];

  api.RequestSubject _subject(FakeRequest r) {
    final categoryLabel = r.categoryLabel;
    return api.RequestSubject(
      kind: 'other',
      label: r.subjectLabel,
      eventId: null,
      caseNumber: null,
      targetType: api.RequestReportTargetType.values
          .where((value) => value.value == r.targetType)
          .firstOrNull,
      category: categoryLabel == null
          ? null
          : api.RequestReportCategory(code: 'r11', label: categoryLabel),
    );
  }

  @override
  Future<api.RequestSummaryResponse> summary() async {
    await FakeCallControl.instance.enter(summaryOp);
    requireAccountSession(_session, path: '/v1/requests/summary');
    return api.RequestSummaryResponse(
      activeCount: _requests.where((r) => r.status == 'under_review').length,
    );
  }

  @override
  Future<api.RequestPageResponse> list(api.RequestGroup group) async {
    await FakeCallControl.instance.enter(listOp);
    requireAccountSession(_session, path: '/v1/requests');
    final items = [
      for (final r in _requests)
        if ((r.status == 'under_review') == (group == api.RequestGroup.active))
          api.RequestItem(
            requestId: r.id,
            type: api.RequestType(r.type),
            status: api.UserRequestStatus(r.status),
            statusDetail: api.RequestStatusDetail(r.statusDetail),
            subject: _subject(r),
            createdAt: r.createdAt,
            updatedAt: r.createdAt,
            deadlineAt: r.deadlineAt,
          ),
    ];
    return api.RequestPageResponse(
      items: items,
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

  @override
  Future<api.RequestDetailResponse> detail(String requestId) async {
    await FakeCallControl.instance.enter(detailOp);
    requireAccountSession(_session, path: '/v1/requests/$requestId');
    final matches = _requests.where((r) => r.id == requestId);
    if (matches.isEmpty) {
      throw fakeClientApiError(
        path: '/v1/requests/$requestId',
        statusCode: 404,
        errorCode: 'REQUEST_NOT_FOUND',
      );
    }
    final r = matches.first;
    return api.RequestDetailResponse(
      requestId: r.id,
      type: api.RequestType(r.type),
      status: api.UserRequestStatus(r.status),
      statusDetail: api.RequestStatusDetail(r.statusDetail),
      subject: _subject(r),
      createdAt: r.createdAt,
      updatedAt: r.createdAt,
      deadlineAt: r.deadlineAt,
      timeline: [
        for (final step in r.timeline)
          api.RequestTimelineEntry(
            statusDetail: api.RequestStatusDetail(step.statusDetail),
            occurredAt: step.occurredAt,
            note: step.note,
          ),
      ],
      reason: r.reason,
      replyOutcome: r.replyOutcome,
      actions: [
        for (final a in r.actions)
          api.RequestAction(kind: a.kind, availableUntil: a.availableUntil),
      ],
      refs: api.RequestRefs(
        eventId: r.eventId,
        participationId: null,
        exportId: r.exportId,
        caseId: r.caseId,
        decisionId: r.decisionId,
      ),
    );
  }
}
