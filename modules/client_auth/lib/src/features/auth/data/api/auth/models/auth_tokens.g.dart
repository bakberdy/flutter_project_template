// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_tokens.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthTokens _$AuthTokensFromJson(Map<String, dynamic> json) {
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
  return AuthTokens(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    tokenType: AuthTokens._read_tokenType(json['token_type']),
    accessExpiresAt: AuthTokens._read_accessExpiresAt(
      json['access_expires_at'],
    ),
    refreshExpiresAt: AuthTokens._read_refreshExpiresAt(
      json['refresh_expires_at'],
    ),
  );
}

Map<String, dynamic> _$AuthTokensToJson(AuthTokens instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
      'token_type': ?AuthTokens._write_tokenType(instance.tokenType),
      'access_expires_at': ?AuthTokens._write_accessExpiresAt(
        instance.accessExpiresAt,
      ),
      'refresh_expires_at': ?AuthTokens._write_refreshExpiresAt(
        instance.refreshExpiresAt,
      ),
    };
