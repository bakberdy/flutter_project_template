// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'password_page_answer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordPageAnswerModel _$PasswordPageAnswerModelFromJson(
  Map<String, dynamic> json,
) => PasswordPageAnswerModel(
  outcome: $enumDecode(_$PasswordPageOutcomeEnumMap, json['outcome']),
  code: json['code'] as String,
  codeVerifier: json['code_verifier'] as String,
  nonce: json['nonce'] as String,
  authorizationEndpoint: json['authorization_endpoint'] as String,
  tokenEndpoint: json['token_endpoint'] as String,
);

Map<String, dynamic> _$PasswordPageAnswerModelToJson(
  PasswordPageAnswerModel instance,
) => <String, dynamic>{
  'outcome': _$PasswordPageOutcomeEnumMap[instance.outcome]!,
  'code': instance.code,
  'code_verifier': instance.codeVerifier,
  'nonce': instance.nonce,
  'authorization_endpoint': instance.authorizationEndpoint,
  'token_endpoint': instance.tokenEndpoint,
};

const _$PasswordPageOutcomeEnumMap = {
  PasswordPageOutcome.success: 'success',
  PasswordPageOutcome.cancelled: 'cancelled',
  PasswordPageOutcome.error: 'error',
};
