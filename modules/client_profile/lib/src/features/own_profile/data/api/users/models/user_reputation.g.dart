// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_reputation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserReputation _$UserReputationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'events_held',
      'attendance_rate_percent',
      'cancellations_90d',
      'force_majeure_cancellations_90d',
    ],
    disallowNullValues: const [
      'events_held',
      'cancellations_90d',
      'force_majeure_cancellations_90d',
    ],
  );
  return UserReputation(
    eventsHeld: UserReputation._read_eventsHeld(json['events_held']),
    attendanceRatePercent: UserReputation._read_attendanceRatePercent(
      json['attendance_rate_percent'],
    ),
    cancellations90d: UserReputation._read_cancellations90d(
      json['cancellations_90d'],
    ),
    forceMajeureCancellations90d:
        UserReputation._read_forceMajeureCancellations90d(
          json['force_majeure_cancellations_90d'],
        ),
    additionalProperties:
        UserReputation._extras(json, 'additionalProperties') == null
        ? const {}
        : UserReputation._readExtras(
            UserReputation._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserReputationToJson(UserReputation instance) =>
    <String, dynamic>{
      'events_held': ?UserReputation._write_eventsHeld(instance.eventsHeld),
      'attendance_rate_percent': UserReputation._write_attendanceRatePercent(
        instance.attendanceRatePercent,
      ),
      'cancellations_90d': ?UserReputation._write_cancellations90d(
        instance.cancellations90d,
      ),
      'force_majeure_cancellations_90d':
          ?UserReputation._write_forceMajeureCancellations90d(
            instance.forceMajeureCancellations90d,
          ),
    };
