// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_consents_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserConsentsResponse _$UserConsentsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'c1',
      'c2',
      'c5',
      'marketing_max_sends_per_7_days',
      'pending_consents',
    ],
    disallowNullValues: const [
      'c1',
      'c2',
      'c5',
      'marketing_max_sends_per_7_days',
      'pending_consents',
    ],
  );
  return UserConsentsResponse(
    c1: UserConsentState.fromJson(json['c1'] as Map<String, dynamic>),
    c2: UserConsentState.fromJson(json['c2'] as Map<String, dynamic>),
    c5: UserConsentState.fromJson(json['c5'] as Map<String, dynamic>),
    marketingMaxSendsPer7Days:
        UserConsentsResponse._read_marketingMaxSendsPer7Days(
          json['marketing_max_sends_per_7_days'],
        ),
    pendingConsents: (json['pending_consents'] as List<dynamic>)
        .map((e) => UserPendingConsent.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        UserConsentsResponse._extras(json, 'additional_properties') == null
        ? const {}
        : UserConsentsResponse._readExtras(
            UserConsentsResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserConsentsResponseToJson(
  UserConsentsResponse instance,
) => <String, dynamic>{
  'c1': instance.c1.toJson(),
  'c2': instance.c2.toJson(),
  'c5': instance.c5.toJson(),
  'marketing_max_sends_per_7_days':
      ?UserConsentsResponse._write_marketingMaxSendsPer7Days(
        instance.marketingMaxSendsPer7Days,
      ),
  'pending_consents': instance.pendingConsents.map((e) => e.toJson()).toList(),
};
