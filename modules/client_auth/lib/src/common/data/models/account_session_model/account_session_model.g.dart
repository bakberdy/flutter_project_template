// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'account_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountSessionModel _$AccountSessionModelFromJson(Map<String, dynamic> json) =>
    AccountSessionModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      userId: json['user_id'] as String,
      sessionId: json['session_id'] as String?,
    );

Map<String, dynamic> _$AccountSessionModelToJson(
  AccountSessionModel instance,
) => <String, dynamic>{
  'access_token': instance.accessToken,
  'refresh_token': instance.refreshToken,
  'user_id': instance.userId,
  'session_id': instance.sessionId,
};
