// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_deletion_preview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDeletionPreviewResponse _$UserDeletionPreviewResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'future_organized_events',
      'notified_participants',
      'active_joins',
      'waitlist_entries',
      'erasure_working_days',
    ],
    disallowNullValues: const [
      'future_organized_events',
      'notified_participants',
      'active_joins',
      'waitlist_entries',
      'erasure_working_days',
    ],
  );
  return UserDeletionPreviewResponse(
    futureOrganizedEvents:
        UserDeletionPreviewResponse._read_futureOrganizedEvents(
          json['future_organized_events'],
        ),
    notifiedParticipants:
        UserDeletionPreviewResponse._read_notifiedParticipants(
          json['notified_participants'],
        ),
    activeJoins: UserDeletionPreviewResponse._read_activeJoins(
      json['active_joins'],
    ),
    waitlistEntries: UserDeletionPreviewResponse._read_waitlistEntries(
      json['waitlist_entries'],
    ),
    erasureWorkingDays: UserDeletionPreviewResponse._read_erasureWorkingDays(
      json['erasure_working_days'],
    ),
    additionalProperties:
        UserDeletionPreviewResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : UserDeletionPreviewResponse._readExtras(
            UserDeletionPreviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserDeletionPreviewResponseToJson(
  UserDeletionPreviewResponse instance,
) => <String, dynamic>{
  'future_organized_events':
      ?UserDeletionPreviewResponse._write_futureOrganizedEvents(
        instance.futureOrganizedEvents,
      ),
  'notified_participants':
      ?UserDeletionPreviewResponse._write_notifiedParticipants(
        instance.notifiedParticipants,
      ),
  'active_joins': ?UserDeletionPreviewResponse._write_activeJoins(
    instance.activeJoins,
  ),
  'waitlist_entries': ?UserDeletionPreviewResponse._write_waitlistEntries(
    instance.waitlistEntries,
  ),
  'erasure_working_days':
      ?UserDeletionPreviewResponse._write_erasureWorkingDays(
        instance.erasureWorkingDays,
      ),
};
