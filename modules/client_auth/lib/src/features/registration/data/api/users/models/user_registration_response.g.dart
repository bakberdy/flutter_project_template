// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_registration_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRegistrationResponse _$UserRegistrationResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['user_id', 'tokens'],
    requiredKeys: const ['user_id', 'tokens'],
    disallowNullValues: const ['user_id', 'tokens'],
  );
  return UserRegistrationResponse(
    userId: json['user_id'] as String,
    tokens: UserSessionTokens.fromJson(json['tokens'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$UserRegistrationResponseToJson(
  UserRegistrationResponse instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'tokens': instance.tokens.toJson(),
};
