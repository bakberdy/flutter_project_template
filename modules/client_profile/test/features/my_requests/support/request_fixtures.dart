import 'package:client_profile/src/features/my_requests/domain/entities/request_action_refs.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';

RequestItem item(
  String id, {
  String type = 'join_request',
  String status = 'under_review',
  String statusDetail = 'pending',
  String subject = 'Hike to Kok Zhailau',
  DateTime? createdAt,
  String? targetType,
  String? categoryLabel,
}) => RequestItem(
  id: id,
  type: type,
  status: status,
  statusDetail: statusDetail,
  subjectLabel: subject,
  createdAt: createdAt ?? DateTime.utc(2026, 11, 20, 10),
  updatedAt: DateTime.utc(2026, 11, 21, 10),
  targetType: targetType,
  categoryLabel: categoryLabel,
);

RequestDetail detail({
  String type = 'export',
  String status = 'done',
  String statusDetail = 'ready',
  List<RequestActionOffer> actions = const [],
  String? reason,
  String? replyOutcome,
  RequestActionRefs refs = const RequestActionRefs(exportId: 'e-1'),
}) => RequestDetail(
  id: 'r-1',
  type: type,
  status: status,
  statusDetail: statusDetail,
  subjectLabel: 'Account',
  createdAt: DateTime.utc(2026, 11, 20, 10),
  updatedAt: DateTime.utc(2026, 11, 21, 10),
  deadlineAt: DateTime.utc(2026, 12, 10, 10),
  reason: reason,
  replyOutcome: replyOutcome,
  timeline: [
    RequestTimelineEntry(
      statusDetail: 'preparing',
      occurredAt: DateTime.utc(2026, 11, 20, 10),
    ),
    RequestTimelineEntry(
      statusDetail: 'ready',
      occurredAt: DateTime.utc(2026, 11, 21, 10),
      note: 'The file is ready',
    ),
  ],
  actions: actions,
  refs: refs,
);
