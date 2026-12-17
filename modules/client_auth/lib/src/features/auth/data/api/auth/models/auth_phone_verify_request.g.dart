// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_phone_verify_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthPhoneVerifyRequest _$AuthPhoneVerifyRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['otp_request_id', 'code'],
    requiredKeys: const ['otp_request_id', 'code'],
    disallowNullValues: const ['otp_request_id', 'code'],
  );
  return AuthPhoneVerifyRequest(
    otpRequestId: json['otp_request_id'] as String,
    code: json['code'] as String,
  );
}

Map<String, dynamic> _$AuthPhoneVerifyRequestToJson(
  AuthPhoneVerifyRequest instance,
) => <String, dynamic>{
  'otp_request_id': instance.otpRequestId,
  'code': instance.code,
};
