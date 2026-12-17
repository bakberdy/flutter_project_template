// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_sms_code_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSmsCodeResponse _$AuthSmsCodeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'otp_request_id',
      'code_length',
      'expires_at',
      'resend_available_at',
    ],
    requiredKeys: const [
      'otp_request_id',
      'code_length',
      'expires_at',
      'resend_available_at',
    ],
    disallowNullValues: const [
      'otp_request_id',
      'code_length',
      'expires_at',
      'resend_available_at',
    ],
  );
  return AuthSmsCodeResponse(
    otpRequestId: json['otp_request_id'] as String,
    codeLength: AuthSmsCodeResponse._read_codeLength(json['code_length']),
    expiresAt: AuthSmsCodeResponse._read_expiresAt(json['expires_at']),
    resendAvailableAt: AuthSmsCodeResponse._read_resendAvailableAt(
      json['resend_available_at'],
    ),
  );
}

Map<String, dynamic> _$AuthSmsCodeResponseToJson(
  AuthSmsCodeResponse instance,
) => <String, dynamic>{
  'otp_request_id': instance.otpRequestId,
  'code_length': ?AuthSmsCodeResponse._write_codeLength(instance.codeLength),
  'expires_at': ?AuthSmsCodeResponse._write_expiresAt(instance.expiresAt),
  'resend_available_at': ?AuthSmsCodeResponse._write_resendAvailableAt(
    instance.resendAvailableAt,
  ),
};
