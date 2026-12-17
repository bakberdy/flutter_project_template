// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_account_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAccountResponse _$UserAccountResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['risk_acknowledgments'],
    disallowNullValues: const ['risk_acknowledgments'],
  );
  return UserAccountResponse(
    riskAcknowledgments: UserRiskAcknowledgments.fromJson(
      json['risk_acknowledgments'] as Map<String, dynamic>,
    ),
    additionalProperties:
        UserAccountResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserAccountResponse._readExtras(
            UserAccountResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserAccountResponseToJson(
  UserAccountResponse instance,
) => <String, dynamic>{
  'risk_acknowledgments': instance.riskAcknowledgments.toJson(),
};
