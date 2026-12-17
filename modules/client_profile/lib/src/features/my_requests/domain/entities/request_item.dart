import 'package:equatable/equatable.dart';

/// One row of My requests (BRQ-02 S8 step 2): the type, the subject (event
/// title, "Account" or a case number), dates and the status. [type] and
/// [statusDetail] are the server's keys; a key this client does not know is
/// shown generically (S8 step 5).
class RequestItem extends Equatable {
  const RequestItem({
    required this.id,
    required this.type,
    required this.status,
    required this.statusDetail,
    required this.subjectLabel,
    required this.createdAt,
    required this.updatedAt,
    this.deadlineAt,
    this.targetType,
    this.categoryLabel,
  });

  final String id;

  /// `appeal`, `join_request`, `export`, `report` or `moderation_decision`.
  final String type;

  /// `under_review`, `approved`, `rejected`, `cancelled` or `done`.
  final String status;
  final String statusDetail;

  /// The event title as written, the localized "Account", or a case number.
  final String subjectLabel;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deadlineAt;

  /// What a report row is about (`event`, `user`, `message`, …); null for
  /// other request types (BRQ-11 S2).
  final String? targetType;

  /// The category the reporter chose, localized; null for other types.
  final String? categoryLabel;

  /// Active (under review) rather than completed.
  bool get isActive => status == 'under_review';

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
  ];
}
