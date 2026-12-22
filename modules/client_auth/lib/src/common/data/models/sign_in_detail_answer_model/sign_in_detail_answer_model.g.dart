// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'sign_in_detail_answer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignInDetailAnswerModel _$SignInDetailAnswerModelFromJson(
  Map<String, dynamic> json,
) => SignInDetailAnswerModel(
  outcome: $enumDecode(_$SignInDetailOutcomeEnumMap, json['outcome']),
  code: json['code'] as String,
  codeVerifier: json['code_verifier'] as String,
  nonce: json['nonce'] as String,
);

Map<String, dynamic> _$SignInDetailAnswerModelToJson(
  SignInDetailAnswerModel instance,
) => <String, dynamic>{
  'outcome': _$SignInDetailOutcomeEnumMap[instance.outcome]!,
  'code': instance.code,
  'code_verifier': instance.codeVerifier,
  'nonce': instance.nonce,
};

const _$SignInDetailOutcomeEnumMap = {
  SignInDetailOutcome.success: 'success',
  SignInDetailOutcome.cancelled: 'cancelled',
  SignInDetailOutcome.error: 'error',
};
