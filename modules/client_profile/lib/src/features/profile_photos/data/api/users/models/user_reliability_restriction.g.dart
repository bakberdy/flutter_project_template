// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_reliability_restriction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserReliabilityRestriction _$UserReliabilityRestrictionFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['since', 'reason', 'decision_id', 'appeal_status'],
    disallowNullValues: const ['since', 'reason', 'decision_id'],
  );
  return UserReliabilityRestriction(
    since: UserReliabilityRestriction._read_since(json['since']),
    reason: json['reason'] as String,
    decisionId: json['decision_id'] as String,
    appealStatus: UserReliabilityRestriction._read_appealStatus(
      json['appeal_status'],
    ),
    additionalProperties:
        UserReliabilityRestriction._extras(json, 'additionalProperties') == null
        ? const {}
        : UserReliabilityRestriction._readExtras(
            UserReliabilityRestriction._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserReliabilityRestrictionToJson(
  UserReliabilityRestriction instance,
) => <String, dynamic>{
  'since': ?UserReliabilityRestriction._write_since(instance.since),
  'reason': instance.reason,
  'decision_id': instance.decisionId,
  'appeal_status': UserReliabilityRestriction._write_appealStatus(
    instance.appealStatus,
  ),
};
