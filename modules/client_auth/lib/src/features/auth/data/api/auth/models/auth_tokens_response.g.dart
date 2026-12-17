// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_tokens_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthTokensResponse _$AuthTokensResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'user_id',
      'tokens',
      'consent_required',
      'session_scope',
      'account_restriction',
    ],
    requiredKeys: const [
      'user_id',
      'tokens',
      'consent_required',
      'session_scope',
      'account_restriction',
    ],
    disallowNullValues: const [
      'user_id',
      'tokens',
      'consent_required',
      'session_scope',
    ],
  );
  return AuthTokensResponse(
    userId: json['user_id'] as String,
    tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
    consentRequired: json['consent_required'] as bool,
    sessionScope: AuthTokensResponse._read_sessionScope(json['session_scope']),
    accountRestriction: json['account_restriction'] == null
        ? null
        : AuthAccountRestriction.fromJson(
            json['account_restriction'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$AuthTokensResponseToJson(AuthTokensResponse instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'tokens': instance.tokens.toJson(),
      'consent_required': instance.consentRequired,
      'session_scope': ?AuthTokensResponse._write_sessionScope(
        instance.sessionScope,
      ),
      'account_restriction': instance.accountRestriction?.toJson(),
    };
