// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_reliability.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserReliability _$UserReliabilityFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['percent', 'confirmations_counted', 'restriction'],
    disallowNullValues: const ['confirmations_counted'],
  );
  return UserReliability(
    percent: UserReliability._read_percent(json['percent']),
    confirmationsCounted: UserReliability._read_confirmationsCounted(
      json['confirmations_counted'],
    ),
    restriction: json['restriction'] == null
        ? null
        : UserReliabilityRestriction.fromJson(
            json['restriction'] as Map<String, dynamic>,
          ),
    additionalProperties:
        UserReliability._extras(json, 'additionalProperties') == null
        ? const {}
        : UserReliability._readExtras(
            UserReliability._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserReliabilityToJson(UserReliability instance) =>
    <String, dynamic>{
      'percent': UserReliability._write_percent(instance.percent),
      'confirmations_counted': ?UserReliability._write_confirmationsCounted(
        instance.confirmationsCounted,
      ),
      'restriction': instance.restriction?.toJson(),
    };
