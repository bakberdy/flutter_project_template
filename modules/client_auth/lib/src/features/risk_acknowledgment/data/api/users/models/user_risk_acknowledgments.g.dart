// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_risk_acknowledgments.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRiskAcknowledgments _$UserRiskAcknowledgmentsFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['participant', 'organizer'],
    disallowNullValues: const ['participant', 'organizer'],
  );
  return UserRiskAcknowledgments(
    participant: UserAcknowledgmentState.fromJson(
      json['participant'] as Map<String, dynamic>,
    ),
    organizer: UserAcknowledgmentState.fromJson(
      json['organizer'] as Map<String, dynamic>,
    ),
    additionalProperties:
        UserRiskAcknowledgments._extras(json, 'additionalProperties') == null
        ? const {}
        : UserRiskAcknowledgments._readExtras(
            UserRiskAcknowledgments._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserRiskAcknowledgmentsToJson(
  UserRiskAcknowledgments instance,
) => <String, dynamic>{
  'participant': instance.participant.toJson(),
  'organizer': instance.organizer.toJson(),
};
