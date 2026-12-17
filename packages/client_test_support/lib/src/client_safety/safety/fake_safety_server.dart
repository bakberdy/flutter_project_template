// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/features/blocks/data/api/blocks_api.dart'
    as blocks;
import 'package:client_safety/src/features/reports/data/api/reports_api.dart'
    as api;
import 'package:client_test_support/src/testing/client_viewer.dart';

/// How a seeded person looks to the block rules of the server.
enum FakeSafetyPersonKind {
  /// An ordinary person: can be blocked.
  member,

  /// A moderator: "moderators cannot be blocked" (BRQ-11 R6).
  moderator,
}

/// The state the safety fakes share, as the server keeps it: the cases, the
/// decisions about the viewer, the blocks, the people the viewer may block
/// and what was filed.
///
/// Seed with the `seed...` methods (one per object status the screens tell
/// apart), reach it with `sl<FakeSafetyServer>()`.
class FakeSafetyServer {
  FakeSafetyServer(this._session);

  final ClientViewerSession _session;

  DateTime get now => _session.now();

  int _caseCounter = 100;

  /// Cases by id (a report, an appeal or a guest complaint).
  final Map<String, api.ReportCaseResponse> cases = {};

  /// Moderation decisions about the viewer by id.
  final Map<String, api.ReportDecisionResponse> decisions = {};

  /// Automated decisions about the viewer by id.
  final Map<String, api.ReportAutomatedDecisionResponse> automatedDecisions =
      {};

  /// The viewer's blocks, as the list returns them.
  final List<blocks.BlockEntry> blockEntries = [];

  /// The people a block can name; an unknown id is "not found".
  final Map<String, ({String name, FakeSafetyPersonKind kind})> people = {};

  /// Target ids that are the viewer's own content ("Report" is refused).
  final Set<String> ownTargetIds = {};

  /// Target ids that do not exist.
  final Set<String> unknownTargetIds = {};

  /// Reports filed, newest last (the request bodies).
  final List<api.ReportCreateRequest> reportsFiled = [];

  /// Idempotency keys of the reports filed, aligned with [reportsFiled].
  final List<String> reportKeys = [];

  /// Appeals filed, newest last.
  final List<api.ReportAppealCreateRequest> appealsFiled = [];

  /// Guest complaints filed, newest last.
  final List<api.ReportGuestComplaintRequest> guestComplaintsFiled = [];

  /// Media ids the evidence upload handed out, newest last.
  final List<String> mediaIds = [];

  /// The case numbers the server hands out.
  String nextCaseNumber() =>
      'KZ-2026-${(++_caseCounter).toString().padLeft(6, '0')}';

  /// A page envelope of [count] items.
  static api.PaginationMeta pageOf(int count) => api.PaginationMeta(
    page: 1,
    limit: 100,
    totalItems: count,
    totalPages: 1,
    hasNext: false,
    hasPrevious: false,
  );

  /// The categories of a target type (BRQ-11 R1; A12 for profile photos).
  /// R10 is system-generated and never offered.
  List<api.ReportCategory> categoriesOf(api.ReportTargetType type) {
    final codes = switch (type) {
      api.ReportTargetType.avatar || api.ReportTargetType.coverPhoto => const [
        api.ReportCategoryCode.r3,
        api.ReportCategoryCode.r5,
        api.ReportCategoryCode.r7,
        api.ReportCategoryCode.r12,
        api.ReportCategoryCode.r13,
        api.ReportCategoryCode.r16,
      ],
      _ => const [
        api.ReportCategoryCode.r1,
        api.ReportCategoryCode.r2,
        api.ReportCategoryCode.r3,
        api.ReportCategoryCode.r4,
        api.ReportCategoryCode.r5,
        api.ReportCategoryCode.r6,
        api.ReportCategoryCode.r7,
        api.ReportCategoryCode.r8,
        api.ReportCategoryCode.r9,
        api.ReportCategoryCode.r11,
        api.ReportCategoryCode.r12,
        api.ReportCategoryCode.r13,
        api.ReportCategoryCode.r14,
        api.ReportCategoryCode.r16,
        api.ReportCategoryCode.r17,
      ],
    };
    return [
      for (final code in codes)
        api.ReportCategory(
          code: code,
          label: categoryLabel(code),
          showsEmergencyHint: code == api.ReportCategoryCode.r1,
          allowsImageRightsClaim: code == api.ReportCategoryCode.r13,
        ),
    ];
  }

  /// The server's localized label of a category.
  static String categoryLabel(api.ReportCategoryCode code) => switch (code) {
    api.ReportCategoryCode.r1 => 'Threat or dangerous behavior',
    api.ReportCategoryCode.r2 => 'Suspected minor',
    api.ReportCategoryCode.r3 => 'Sexual content or solicitation',
    api.ReportCategoryCode.r4 => 'Fraud, undisclosed money, phishing',
    api.ReportCategoryCode.r5 => 'Illegal content',
    api.ReportCategoryCode.r6 => 'Harassment or stalking',
    api.ReportCategoryCode.r7 => 'Discrimination',
    api.ReportCategoryCode.r8 => 'Restricted advertising in user content',
    api.ReportCategoryCode.r9 => 'Organizer no-show or event differs from card',
    api.ReportCategoryCode.r10 => 'Participant no-show pattern',
    api.ReportCategoryCode.r11 => 'Spam',
    api.ReportCategoryCode.r12 => 'Impersonation',
    api.ReportCategoryCode.r13 => 'My image is published without consent',
    api.ReportCategoryCode.r14 => 'Political assembly',
    api.ReportCategoryCode.r15 => 'Platform action',
    api.ReportCategoryCode.r16 => 'Other',
    api.ReportCategoryCode.r17 => 'Sexual-purpose or dating event',
  };

  // ---------------------------------------------------------------- cases

  /// Seeds a case of the viewer in [status] (BRQ-11 4.6: Received, In review,
  /// Answered, Appealed, Closed). The timeline holds every step up to
  /// [status]. A reply exists from Answered on; [canAppeal] is the server's
  /// 14-day window (S2 step 3), [appealUntil] its end.
  api.ReportCaseResponse seedCase({
    String id = 'case-1',
    String number = 'KZ-2026-000123',
    api.ReportCaseStatus status = api.ReportCaseStatus.received,
    api.ReportCaseKind kind = api.ReportCaseKind.report,
    api.ReportTargetType targetType = api.ReportTargetType.event,
    String targetTitle = 'Kok-Zhailau hike together',
    api.ReportCategoryCode category = api.ReportCategoryCode.r11,
    DateTime? createdAt,
    DateTime? dueAt,
    bool? canAppeal,
    DateTime? appealUntil,
    String replyText = 'We reviewed the report and answered it.',
    api.ReportCaseOutcome? outcome = api.ReportCaseOutcome.actionTaken,
    api.ReportAppealOutcome? appealOutcome,
    String? appealCaseId,
    api.ReportAppealSubject? appealOf,
  }) {
    final created = createdAt ?? now.subtract(const Duration(days: 3));
    final due = dueAt ?? created.add(const Duration(days: 20));
    final steps = <api.ReportCaseStatus>[
      api.ReportCaseStatus.received,
      if (status != api.ReportCaseStatus.received)
        api.ReportCaseStatus.inReview,
      if (status == api.ReportCaseStatus.answered ||
          status == api.ReportCaseStatus.appealed ||
          status == api.ReportCaseStatus.closed)
        api.ReportCaseStatus.answered,
      if (status == api.ReportCaseStatus.appealed)
        api.ReportCaseStatus.appealed,
      if (status == api.ReportCaseStatus.closed) api.ReportCaseStatus.closed,
    ];
    final answered =
        steps.contains(api.ReportCaseStatus.answered) || appealOutcome != null;
    final response = api.ReportCaseResponse(
      caseId: id,
      caseNumber: number,
      kind: kind,
      target: api.ReportTargetSummary(
        targetType: targetType,
        targetId: 'target-1',
        title: targetTitle,
      ),
      category: api.ReportCategoryLabel(
        code: category,
        label: categoryLabel(category),
      ),
      description: 'It happened at the meetup.',
      evidence: const [],
      happenedOffline: false,
      offlineDate: null,
      contactAllowed: false,
      status: status,
      createdAt: created,
      dueAt: due,
      reviewDueAt: null,
      timeline: [
        for (var i = 0; i < steps.length; i++)
          api.ReportCaseTimelineEntry(
            status: steps[i],
            occurredAt: created.add(Duration(hours: i + 1)),
          ),
      ],
      reply: answered
          ? api.ReportCaseReply(
              text: replyText,
              repliedAt: created.add(const Duration(days: 1)),
              outcome: outcome,
              appealOutcome: appealOutcome,
            )
          : null,
      appealUntil: appealUntil,
      canAppeal: canAppeal ?? status == api.ReportCaseStatus.answered,
      appealCaseId: appealCaseId,
      appealOf: appealOf,
    );
    cases[id] = response;
    return response;
  }

  // ----------------------------------------------------------- decisions

  /// Seeds a moderation action about the viewer (BRQ-11 4.2, AC6): the rule
  /// and the facts, never the reporter. [canAppeal] is the 14-day window.
  api.ReportDecisionResponse seedDecision({
    String id = 'decision-1',
    String title = 'Your account is suspended',
    api.ReportDecisionType type = api.ReportDecisionType.suspend,
    String ruleCode = 'R6',
    String ruleTitle = 'Harassment or stalking',
    String facts = 'Three participants described repeated unwanted messages.',
    DateTime? decidedAt,
    DateTime? endsAt,
    bool canAppeal = true,
    DateTime? appealUntil,
    String? appealCaseId,
    api.ReportDecisionStatus status = api.ReportDecisionStatus.active,
  }) {
    final decided = decidedAt ?? now.subtract(const Duration(days: 2));
    final response = api.ReportDecisionResponse(
      moderationActionId: id,
      decisionType: type,
      title: title,
      restrictionKind: null,
      target: api.ReportTargetSummary(
        targetType: api.ReportTargetType.user,
        targetId: _session.viewer.userId,
        title: 'You',
      ),
      rule: api.ReportRule(code: ruleCode, title: ruleTitle),
      facts: facts,
      decidedAt: decided,
      startsAt: decided,
      endsAt: endsAt,
      status: status,
      appealUntil: appealUntil,
      canAppeal: canAppeal,
      appealCaseId: appealCaseId,
    );
    decisions[id] = response;
    return response;
  }

  /// Seeds an automated measure about the viewer (BRQ-11 S4, R7, AC8):
  /// Applied or Lifted (4.6). With [withMetric] the notice has its "Why"
  /// section; [appealCaseId] with [appealStatus] and [appealOutcome] is an
  /// appeal already filed.
  api.ReportAutomatedDecisionResponse seedAutomatedDecision({
    String id = 'auto-1',
    api.ReportAutomatedDecisionType type =
        api.ReportAutomatedDecisionType.approvalOnlyJoining,
    String title = 'Approval-only joining',
    String explanation =
        'You can join only events that need the organizer approval.',
    bool withMetric = true,
    String metricLabel = 'Reliability over the last 10 events',
    String comparisonText = '40 % < 50 %',
    String howToLift = 'Reach 50 % reliability over your next events.',
    DateTime? appliedAt,
    DateTime? endsAt,
    api.ReportAutomatedDecisionStatus status =
        api.ReportAutomatedDecisionStatus.applied,
    DateTime? liftedAt,
    bool canAppeal = true,
    String? appealCaseId,
    api.ReportCaseStatus? appealStatus,
    api.ReportAppealOutcome? appealOutcome,
  }) {
    final response = api.ReportAutomatedDecisionResponse(
      automatedDecisionId: id,
      decisionType: type,
      title: title,
      explanation: explanation,
      metric: withMetric
          ? api.ReportAutomatedDecisionMetric(
              label: metricLabel,
              value: 40,
              threshold: 50,
              unit: api.ReportMetricUnit.percent,
              comparisonText: comparisonText,
            )
          : null,
      howToLift: howToLift,
      subject: null,
      appliedAt: appliedAt ?? now.subtract(const Duration(days: 2)),
      endsAt: endsAt,
      status: status,
      liftedAt: status == api.ReportAutomatedDecisionStatus.lifted
          ? (liftedAt ?? now.subtract(const Duration(days: 1)))
          : null,
      liftReason: status == api.ReportAutomatedDecisionStatus.lifted
          ? api.LiftReason.metricRecovered
          : null,
      canAppeal: canAppeal,
      appealCaseId: appealCaseId,
      appealStatus: appealStatus,
      appealOutcome: appealOutcome,
    );
    automatedDecisions[id] = response;
    return response;
  }

  // --------------------------------------------------------------- blocks

  /// A person a block can name.
  void seedPerson(
    String userId,
    String name, {
    FakeSafetyPersonKind kind = FakeSafetyPersonKind.member,
  }) => people[userId] = (name: name, kind: kind);

  /// Seeds a block of the viewer (a person is registered with it).
  void seedBlock(String userId, String name, {DateTime? at}) {
    seedPerson(userId, name);
    blockEntries.add(
      blocks.BlockEntry(
        blockedUser: personRef(userId, name),
        createdAt: at ?? now.subtract(const Duration(days: 1)),
      ),
    );
  }

  /// The person as the blocks contract names them.
  blocks.PersonRef personRef(String userId, String name) => blocks.PersonRef(
    userId: userId,
    displayName: name,
    avatar: null,
    isDeleted: false,
  );
}
