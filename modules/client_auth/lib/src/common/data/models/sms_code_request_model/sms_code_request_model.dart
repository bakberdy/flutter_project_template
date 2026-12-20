import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sms_code_request_model.g.dart';

/// A code the server sent by SMS.
@JsonSerializable()
class SmsCodeRequestModel extends SmsCodeRequest {
  const SmsCodeRequestModel({
    required super.otpRequestId,
    required super.codeLength,
    required super.expiresAt,
    required super.resendAvailableAt,
  });

  factory SmsCodeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SmsCodeRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$SmsCodeRequestModelToJson(this);
}
