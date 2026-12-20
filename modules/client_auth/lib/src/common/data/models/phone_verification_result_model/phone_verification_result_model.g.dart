// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'phone_verification_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhoneVerifiedResultModel _$PhoneVerifiedResultModelFromJson(
  Map<String, dynamic> json,
) => PhoneVerifiedResultModel();

Map<String, dynamic> _$PhoneVerifiedResultModelToJson(
  PhoneVerifiedResultModel instance,
) => <String, dynamic>{};

PhoneLinkRequiredResultModel _$PhoneLinkRequiredResultModelFromJson(
  Map<String, dynamic> json,
) => PhoneLinkRequiredResultModel(
  linkToken: json['link_token'] as String,
  linkExpiresAt: DateTime.parse(json['link_expires_at'] as String),
  existingAccount: LinkedAccountModel.fromJson(
    json['existing_account'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$PhoneLinkRequiredResultModelToJson(
  PhoneLinkRequiredResultModel instance,
) => <String, dynamic>{
  'link_token': instance.linkToken,
  'link_expires_at': instance.linkExpiresAt.toIso8601String(),
  'existing_account': instance.existingAccount.toJson(),
};
