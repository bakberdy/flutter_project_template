import 'package:equatable/equatable.dart';

/// What deleting the account does (BRQ-02 S5 step 1): counts of future
/// organized events (cancelled, their participants notified), joins and
/// waitlist entries (removed), and the working days until erasure (R7).
class DeletionPreview extends Equatable {
  const DeletionPreview({
    required this.futureOrganizedEvents,
    required this.notifiedParticipants,
    required this.activeJoins,
    required this.waitlistEntries,
    required this.erasureWorkingDays,
  });

  final int futureOrganizedEvents;
  final int notifiedParticipants;
  final int activeJoins;
  final int waitlistEntries;
  final int erasureWorkingDays;

  @override
  List<Object?> get props => [
    futureOrganizedEvents,
    notifiedParticipants,
    activeJoins,
    waitlistEntries,
    erasureWorkingDays,
  ];
}
