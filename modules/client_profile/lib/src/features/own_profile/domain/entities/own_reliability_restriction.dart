import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:equatable/equatable.dart';

/// The reliability restriction of the user (BRQ-02 S3.3, R5).
class OwnReliabilityRestriction extends Equatable {
  const OwnReliabilityRestriction({
    required this.since,
    required this.reason,
    required this.decisionId,
    this.appealStatus,
  });

  final DateTime since;

  /// Localized by the server, with the metric and the threshold.
  final String reason;

  /// The automated decision the Appeal action targets.
  final String decisionId;

  /// Null while no appeal was made: the Appeal action is offered.
  final OwnAppealStatus? appealStatus;

  @override
  List<Object?> get props => [since, reason, decisionId, appealStatus];
}
