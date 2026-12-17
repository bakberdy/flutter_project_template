// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_refresh_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthRefreshRequest _$AuthRefreshRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['refresh_token'],
    requiredKeys: const ['refresh_token'],
    disallowNullValues: const ['refresh_token'],
  );
  return AuthRefreshRequest(refreshToken: json['refresh_token'] as String);
}

Map<String, dynamic> _$AuthRefreshRequestToJson(AuthRefreshRequest instance) =>
    <String, dynamic>{'refresh_token': instance.refreshToken};
