// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_sms_code_verify_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSmsCodeVerifyRequest _$AuthSmsCodeVerifyRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['otp_request_id', 'code', 'device'],
    requiredKeys: const ['otp_request_id', 'code', 'device'],
    disallowNullValues: const ['otp_request_id', 'code', 'device'],
  );
  return AuthSmsCodeVerifyRequest(
    otpRequestId: json['otp_request_id'] as String,
    code: json['code'] as String,
    device: AuthDeviceInfo.fromJson(json['device'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AuthSmsCodeVerifyRequestToJson(
  AuthSmsCodeVerifyRequest instance,
) => <String, dynamic>{
  'otp_request_id': instance.otpRequestId,
  'code': instance.code,
  'device': instance.device.toJson(),
};
