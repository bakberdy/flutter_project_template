import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:equatable/equatable.dart';

/// Whether the person's acknowledgment is current and which document
/// versions it links to (BRQ-01 AC15).
class RiskAcknowledgmentState extends Equatable {
  const RiskAcknowledgmentState({
    required this.isCurrent,
    required this.documents,
  });

  /// False: the acknowledgment is shown before the join or publication.
  final bool isCurrent;
  final List<AcknowledgmentDocument> documents;

  @override
  List<Object?> get props => [isCurrent, documents];
}
