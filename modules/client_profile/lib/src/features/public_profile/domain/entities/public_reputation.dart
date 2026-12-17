import 'package:equatable/equatable.dart';

/// The organizer reputation of someone else's profile (BRQ-02 S2, R3, AC3):
/// present only after the person holds a recorded event.
class PublicReputation extends Equatable {
  const PublicReputation({
    required this.eventsHeld,
    required this.cancellations90d,
    required this.forceMajeureCancellations90d,
    this.attendanceRatePercent,
  });

  final int eventsHeld;

  /// Whole percent; null below 3 recorded events (R3).
  final int? attendanceRatePercent;

  final int cancellations90d;

  /// Shown separately from [cancellations90d].
  final int forceMajeureCancellations90d;

  @override
  List<Object?> get props => [
    eventsHeld,
    attendanceRatePercent,
    cancellations90d,
    forceMajeureCancellations90d,
  ];
}
