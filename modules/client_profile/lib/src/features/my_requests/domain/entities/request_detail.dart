import 'package:client_profile/src/features/my_requests/domain/entities/request_action_kind.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_action_refs.dart';
import 'package:equatable/equatable.dart';

/// A step of a request's status timeline (BRQ-02 S8 step 4).
class RequestTimelineEntry extends Equatable {
  const RequestTimelineEntry({
    required this.statusDetail,
    required this.occurredAt,
    this.note,
  });

  final String statusDetail;
  final DateTime occurredAt;

  /// The localized reason of the step, for example "Event started".
  final String? note;

  @override
  List<Object?> get props => [statusDetail, occurredAt, note];
}

/// An action the request's state allows (`RequestAction`).
class RequestActionOffer extends Equatable {
  const RequestActionOffer({required this.kind, this.availableUntil});

  /// The server's key; the ones this client knows are shown.
  final String kind;

  /// End of the appeal window (14 days) or of the export link (7 days).
  final DateTime? availableUntil;

  /// The known kind, or null.
  RequestActionKind? get known => switch (kind) {
    'cancel_join_request' => RequestActionKind.cancelJoinRequest,
    'download_export' => RequestActionKind.downloadExport,
    'open_reply' => RequestActionKind.openReply,
    'appeal' => RequestActionKind.appeal,
    _ => null,
  };

  @override
  List<Object?> get props => [kind, availableUntil];
}

/// One request opened (BRQ-02 S8 step 4): the status timeline with dates,
/// the reply or reason, and the actions allowed in the current state.
class RequestDetail extends Equatable {
  const RequestDetail({
    required this.id,
    required this.type,
    required this.status,
    required this.statusDetail,
    required this.subjectLabel,
    required this.createdAt,
    required this.updatedAt,
    required this.timeline,
    required this.actions,
    required this.refs,
    this.deadlineAt,
    this.targetType,
    this.categoryLabel,
    this.reason,
    this.replyOutcome,
  });

  final String id;
  final String type;
  final String status;
  final String statusDetail;
  final String subjectLabel;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deadlineAt;

  /// What a report row is about (`event`, `user`, `message`, …); null for
  /// other request types (BRQ-11 S2).
  final String? targetType;

  /// The category the reporter chose, localized; null for other types.
  final String? categoryLabel;

  /// The localized reason of a decision or a rejection.
  final String? reason;

  /// `action_taken` or `no_violation_found`: all a reporter sees about
  /// another user's sanction (BRQ-11 A8).
  final String? replyOutcome;
  final List<RequestTimelineEntry> timeline;
  final List<RequestActionOffer> actions;
  final RequestActionRefs refs;

  @override
  List<Object?> get props => [
    id,
    type,
    status,
    statusDetail,
    subjectLabel,
    createdAt,
    updatedAt,
    deadlineAt,
    targetType,
    categoryLabel,
    reason,
    replyOutcome,
    timeline,
    actions,
    refs.eventId,
    refs.participationId,
    refs.exportId,
    refs.caseId,
    refs.decisionId,
  ];
}
