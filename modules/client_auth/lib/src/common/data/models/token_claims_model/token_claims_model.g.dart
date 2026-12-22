// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'token_claims_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TokenClaimsModel _$TokenClaimsModelFromJson(Map<String, dynamic> json) =>
    TokenClaimsModel(
      sub: json['sub'] as String?,
      sid: json['sid'] as String?,
      nonce: json['nonce'] as String?,
    );

Map<String, dynamic> _$TokenClaimsModelToJson(TokenClaimsModel instance) =>
    <String, dynamic>{
      'sub': instance.sub,
      'sid': instance.sid,
      'nonce': instance.nonce,
    };
