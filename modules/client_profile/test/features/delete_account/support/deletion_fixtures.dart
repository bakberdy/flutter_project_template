import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';

const preview = DeletionPreview(
  futureOrganizedEvents: 2,
  notifiedParticipants: 9,
  activeJoins: 1,
  waitlistEntries: 3,
  erasureWorkingDays: 15,
);

const emptyPreview = DeletionPreview(
  futureOrganizedEvents: 0,
  notifiedParticipants: 0,
  activeJoins: 0,
  waitlistEntries: 0,
  erasureWorkingDays: 15,
);

final requested = DeletionRequested(dueOn: DateTime(2026, 12, 21));
