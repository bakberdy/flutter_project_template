import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability_restriction.dart';
import 'package:equatable/equatable.dart';

/// The user's own reliability: private, shown only on the own profile
/// (BRQ-02 S3, R1, R4, AC1).
class OwnReliability extends Equatable {
  const OwnReliability({
    required this.confirmationsCounted,
    this.percent,
    this.restriction,
  });

  /// Whole percent; null with no confirmations.
  final int? percent;

  /// Confirmed events counted, at most 10. The restriction applies only
  /// from 5.
  final int confirmationsCounted;

  final OwnReliabilityRestriction? restriction;

  @override
  List<Object?> get props => [percent, confirmationsCounted, restriction];
}
