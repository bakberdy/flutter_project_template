// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/features/reports/data/api/reports_api.dart';
import 'package:client_safety/src/features/reports/data/datasources/reports_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_safety_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The report operations of a signed-in user (BRQ-11 S1-S4): the categories
/// of a target, the report, the cases, the decisions and the appeal.
///
/// Plays the server's rules: a guest gets 401 (the in-app report is for
/// signed-in users, BRQ-11 4.2); the same user, target and category get the
/// existing case (A3); the viewer's own content is refused
/// (`CANNOT_REPORT_OWN_CONTENT`, A6); an unknown target is
/// `REPORT_TARGET_NOT_FOUND`; an appeal of something that cannot be
/// appealed is `REPORT_APPEAL_WINDOW_CLOSED` (the window passed),
/// `REPORT_APPEAL_ALREADY_FILED` or `REPORT_APPEAL_SUBJECT_NOT_FOUND`.
class FakeReportsRemoteDataSource implements ReportsRemoteDataSource {
  FakeReportsRemoteDataSource(this._server, this._session);

  final FakeSafetyServer _server;
  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const categoriesOp = 'reports.categories';
  static const getCaseOp = 'reports.get_case';
  static const getDecisionOp = 'reports.get_decision';
  static const getAutomatedDecisionOp = 'reports.get_automated_decision';
  static const createAppealOp = 'reports.create_appeal';
  static const createOp = 'reports.create';

  void _requireSignedIn(String path, String method) {
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
  }

  @override
  Future<ReportCategoryPageResponse> categories(ReportTargetType type) async {
    await FakeCallControl.instance.enter(categoriesOp);
    _requireSignedIn('/v1/report-categories', 'GET');
    final items = _server.categoriesOf(type);
    return ReportCategoryPageResponse(
      items: items,
      pagination: FakeSafetyServer.pageOf(items.length),
    );
  }

  @override
  Future<ReportCaseResponse> getCase(String caseId) async {
    await FakeCallControl.instance.enter(getCaseOp);
    final path = '/v1/reports/$caseId';
    _requireSignedIn(path, 'GET');
    return _server.cases[caseId] ??
        (throw fakeClientApiError(
          path: path,
          statusCode: 404,
          errorCode: 'REPORT_CASE_NOT_FOUND',
        ));
  }

  @override
  Future<ReportDecisionResponse> getDecision(String decisionId) async {
    await FakeCallControl.instance.enter(getDecisionOp);
    final path = '/v1/decisions/$decisionId';
    _requireSignedIn(path, 'GET');
    return _server.decisions[decisionId] ??
        (throw fakeClientApiError(
          path: path,
          statusCode: 404,
          errorCode: 'REPORT_DECISION_NOT_FOUND',
        ));
  }

  @override
  Future<ReportAutomatedDecisionResponse> getAutomatedDecision(
    String decisionId,
  ) async {
    await FakeCallControl.instance.enter(getAutomatedDecisionOp);
    final path = '/v1/automated-decisions/$decisionId';
    _requireSignedIn(path, 'GET');
    return _server.automatedDecisions[decisionId] ??
        (throw fakeClientApiError(
          path: path,
          statusCode: 404,
          errorCode: 'REPORT_DECISION_NOT_FOUND',
        ));
  }

  @override
  Future<ReportCaseCreatedResponse> create({
    required ReportCreateRequest body,
    required String idempotencyKey,
  }) async {
    await FakeCallControl.instance.enter(createOp);
    const path = '/v1/reports';
    _requireSignedIn(path, 'POST');
    final targetId = body.targetId;
    if (targetId != null && _server.ownTargetIds.contains(targetId)) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 403,
        errorCode: 'CANNOT_REPORT_OWN_CONTENT',
      );
    }
    if (targetId != null && _server.unknownTargetIds.contains(targetId)) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 404,
        errorCode: 'REPORT_TARGET_NOT_FOUND',
      );
    }
    // The same user, target and category: the existing case (A3).
    for (var i = 0; i < _server.reportsFiled.length; i++) {
      final filed = _server.reportsFiled[i];
      if (filed.targetType == body.targetType &&
          filed.targetId == body.targetId &&
          filed.category == body.category) {
        final existing = _server.cases.values.firstWhere(
          (c) =>
              c.target.targetType == body.targetType &&
              c.target.targetId == body.targetId &&
              c.category.code == body.category,
        );
        return _created(existing, isExisting: true);
      }
    }
    _server.reportsFiled.add(body);
    _server.reportKeys.add(idempotencyKey);
    final now = _server.now;
    final id = 'case-${_server.cases.length + 1}';
    final created = _server.seedCase(
      id: id,
      number: _server.nextCaseNumber(),
      targetType: body.targetType,
      category: body.category,
      createdAt: now,
      dueAt: now.add(const Duration(days: 20)),
    );
    return _created(created, isExisting: false);
  }

  @override
  Future<ReportCaseCreatedResponse> createAppeal({
    required ReportAppealCreateRequest body,
    required String idempotencyKey,
  }) async {
    await FakeCallControl.instance.enter(createAppealOp);
    const path = '/v1/appeals';
    _requireSignedIn(path, 'POST');
    final id = body.subjectId;
    final (
      bool exists,
      bool canAppeal,
      String? filedCaseId,
    ) = switch (body.subjectType) {
      ReportAppealSubjectType.caseReply => (
        _server.cases.containsKey(id),
        _server.cases[id]?.canAppeal ?? false,
        _server.cases[id]?.appealCaseId,
      ),
      ReportAppealSubjectType.moderationDecision => (
        _server.decisions.containsKey(id),
        _server.decisions[id]?.canAppeal ?? false,
        _server.decisions[id]?.appealCaseId,
      ),
      ReportAppealSubjectType.automatedDecision => (
        _server.automatedDecisions.containsKey(id),
        _server.automatedDecisions[id]?.canAppeal ?? false,
        _server.automatedDecisions[id]?.appealCaseId,
      ),
    };
    if (!exists) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 404,
        errorCode: 'REPORT_APPEAL_SUBJECT_NOT_FOUND',
      );
    }
    if (filedCaseId != null) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'REPORT_APPEAL_ALREADY_FILED',
      );
    }
    if (!canAppeal) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'REPORT_APPEAL_WINDOW_CLOSED',
      );
    }
    _server.appealsFiled.add(body);
    final caseId = 'appeal-${_server.appealsFiled.length}';
    final now = _server.now;
    final created = _server.seedCase(
      id: caseId,
      number: _server.nextCaseNumber(),
      kind: ReportCaseKind.appeal,
      createdAt: now,
      dueAt: now.add(const Duration(days: 20)),
      canAppeal: false,
    );
    _markAppealed(body, caseId);
    return _created(created, isExisting: false);
  }

  /// The appealed object now names its appeal case and cannot be appealed
  /// again (the server reloads show it).
  void _markAppealed(ReportAppealCreateRequest body, String caseId) {
    final id = body.subjectId;
    switch (body.subjectType) {
      case ReportAppealSubjectType.caseReply:
        final json = (_server.cases[id] ?? (throw StateError(id))).toJson()
          ..['appeal_case_id'] = caseId
          ..['can_appeal'] = false
          ..['status'] = 'appealed';
        _server.cases[id] = ReportCaseResponse.fromJson(json);
      case ReportAppealSubjectType.moderationDecision:
        final json = (_server.decisions[id] ?? (throw StateError(id))).toJson()
          ..['appeal_case_id'] = caseId
          ..['can_appeal'] = false;
        _server.decisions[id] = ReportDecisionResponse.fromJson(json);
      case ReportAppealSubjectType.automatedDecision:
        final json =
            (_server.automatedDecisions[id] ?? (throw StateError(id))).toJson()
              ..['appeal_case_id'] = caseId
              ..['appeal_status'] = 'received'
              ..['can_appeal'] = false;
        _server.automatedDecisions[id] =
            ReportAutomatedDecisionResponse.fromJson(json);
    }
  }

  ReportCaseCreatedResponse _created(
    ReportCaseResponse source, {
    required bool isExisting,
  }) => ReportCaseCreatedResponse(
    caseId: source.caseId,
    caseNumber: source.caseNumber,
    kind: source.kind,
    status: source.status,
    createdAt: source.createdAt,
    dueAt: source.dueAt,
    reviewDueAt: source.reviewDueAt,
    isExisting: isExisting,
  );
}
