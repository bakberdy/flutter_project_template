// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_refresh_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthRefreshResponse _$AuthRefreshResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'tokens',
      'consent_required',
      'session_scope',
      'account_restriction',
    ],
    requiredKeys: const [
      'tokens',
      'consent_required',
      'session_scope',
      'account_restriction',
    ],
    disallowNullValues: const ['tokens', 'consent_required', 'session_scope'],
  );
  return AuthRefreshResponse(
    tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
    consentRequired: json['consent_required'] as bool,
    sessionScope: AuthRefreshResponse._read_sessionScope(json['session_scope']),
    accountRestriction: json['account_restriction'] == null
        ? null
        : AuthAccountRestriction.fromJson(
            json['account_restriction'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$AuthRefreshResponseToJson(
  AuthRefreshResponse instance,
) => <String, dynamic>{
  'tokens': instance.tokens.toJson(),
  'consent_required': instance.consentRequired,
  'session_scope': ?AuthRefreshResponse._write_sessionScope(
    instance.sessionScope,
  ),
  'account_restriction': instance.accountRestriction?.toJson(),
};
