// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'sms_code_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SmsCodeRequestModel _$SmsCodeRequestModelFromJson(Map<String, dynamic> json) =>
    SmsCodeRequestModel(
      otpRequestId: json['otp_request_id'] as String,
      codeLength: (json['code_length'] as num).toInt(),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      resendAvailableAt: DateTime.parse(json['resend_available_at'] as String),
    );

Map<String, dynamic> _$SmsCodeRequestModelToJson(
  SmsCodeRequestModel instance,
) => <String, dynamic>{
  'otp_request_id': instance.otpRequestId,
  'code_length': instance.codeLength,
  'expires_at': instance.expiresAt.toIso8601String(),
  'resend_available_at': instance.resendAvailableAt.toIso8601String(),
};
