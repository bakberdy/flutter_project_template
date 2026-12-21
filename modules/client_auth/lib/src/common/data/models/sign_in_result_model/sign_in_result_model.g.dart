// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'sign_in_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignedInResultModel _$SignedInResultModelFromJson(Map<String, dynamic> json) =>
    SignedInResultModel(
      userId: json['user_id'] as String,
      tokens: SessionTokensModel.fromJson(
        json['tokens'] as Map<String, dynamic>,
      ),
      consentRequired: json['consent_required'] as bool? ?? false,
      restriction: json['restriction'] == null
          ? null
          : AccountRestrictionModel.fromJson(
              json['restriction'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$SignedInResultModelToJson(
  SignedInResultModel instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'tokens': instance.tokens.toJson(),
  'consent_required': instance.consentRequired,
  'restriction': instance.restriction?.toJson(),
};

RegistrationRequiredResultModel _$RegistrationRequiredResultModelFromJson(
  Map<String, dynamic> json,
) => RegistrationRequiredResultModel(
  registrationToken: json['registration_token'] as String,
  expiresAt: DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$RegistrationRequiredResultModelToJson(
  RegistrationRequiredResultModel instance,
) => <String, dynamic>{
  'registration_token': instance.registrationToken,
  'expires_at': instance.expiresAt.toIso8601String(),
};
