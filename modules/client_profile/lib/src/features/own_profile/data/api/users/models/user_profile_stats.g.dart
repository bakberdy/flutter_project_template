// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_profile_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileStats _$UserProfileStatsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['events_created', 'events_attended', 'reputation'],
    disallowNullValues: const ['events_created', 'events_attended'],
  );
  return UserProfileStats(
    eventsCreated: UserProfileStats._read_eventsCreated(json['events_created']),
    eventsAttended: UserProfileStats._read_eventsAttended(
      json['events_attended'],
    ),
    reputation: json['reputation'] == null
        ? null
        : UserReputation.fromJson(json['reputation'] as Map<String, dynamic>),
    additionalProperties:
        UserProfileStats._extras(json, 'additionalProperties') == null
        ? const {}
        : UserProfileStats._readExtras(
            UserProfileStats._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserProfileStatsToJson(UserProfileStats instance) =>
    <String, dynamic>{
      'events_created': ?UserProfileStats._write_eventsCreated(
        instance.eventsCreated,
      ),
      'events_attended': ?UserProfileStats._write_eventsAttended(
        instance.eventsAttended,
      ),
      'reputation': instance.reputation?.toJson(),
    };
