// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_session_tokens.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSessionTokens _$UserSessionTokensFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'access_token',
      'refresh_token',
      'token_type',
      'access_expires_at',
      'refresh_expires_at',
    ],
    requiredKeys: const [
      'access_token',
      'refresh_token',
      'token_type',
      'access_expires_at',
      'refresh_expires_at',
    ],
    disallowNullValues: const [
      'access_token',
      'refresh_token',
      'token_type',
      'access_expires_at',
      'refresh_expires_at',
    ],
  );
  return UserSessionTokens(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    tokenType: UserSessionTokens._read_tokenType(json['token_type']),
    accessExpiresAt: UserSessionTokens._read_accessExpiresAt(
      json['access_expires_at'],
    ),
    refreshExpiresAt: UserSessionTokens._read_refreshExpiresAt(
      json['refresh_expires_at'],
    ),
  );
}

Map<String, dynamic> _$UserSessionTokensToJson(UserSessionTokens instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
      'token_type': ?UserSessionTokens._write_tokenType(instance.tokenType),
      'access_expires_at': ?UserSessionTokens._write_accessExpiresAt(
        instance.accessExpiresAt,
      ),
      'refresh_expires_at': ?UserSessionTokens._write_refreshExpiresAt(
        instance.refreshExpiresAt,
      ),
    };
