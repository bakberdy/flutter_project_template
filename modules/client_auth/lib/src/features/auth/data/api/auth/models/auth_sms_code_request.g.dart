// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_sms_code_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSmsCodeRequest _$AuthSmsCodeRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['phone'],
    requiredKeys: const ['phone'],
    disallowNullValues: const ['phone'],
  );
  return AuthSmsCodeRequest(phone: json['phone'] as String);
}

Map<String, dynamic> _$AuthSmsCodeRequestToJson(AuthSmsCodeRequest instance) =>
    <String, dynamic>{'phone': instance.phone};
