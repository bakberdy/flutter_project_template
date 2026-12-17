// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_sign_in_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthRegistrationRequired _$AuthRegistrationRequiredFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'registration_token',
      'registration_expires_at',
      'identity_kind',
    ],
    requiredKeys: const [
      'registration_token',
      'registration_expires_at',
      'identity_kind',
    ],
    disallowNullValues: const [
      'registration_token',
      'registration_expires_at',
      'identity_kind',
    ],
  );
  return AuthRegistrationRequired(
    registrationToken: json['registration_token'] as String,
    registrationExpiresAt: AuthRegistrationRequired._read_registrationExpiresAt(
      json['registration_expires_at'],
    ),
    identityKind: AuthRegistrationRequired._read_identityKind(
      json['identity_kind'],
    ),
  );
}

Map<String, dynamic> _$AuthRegistrationRequiredToJson(
  AuthRegistrationRequired instance,
) => <String, dynamic>{
  'registration_token': instance.registrationToken,
  'registration_expires_at':
      ?AuthRegistrationRequired._write_registrationExpiresAt(
        instance.registrationExpiresAt,
      ),
  'identity_kind': ?AuthRegistrationRequired._write_identityKind(
    instance.identityKind,
  ),
};

AuthSignedIn _$AuthSignedInFromJson(Map<String, dynamic> json) {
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
  return AuthSignedIn(
    userId: json['user_id'] as String,
    tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
    consentRequired: json['consent_required'] as bool,
    sessionScope: AuthSignedIn._read_sessionScope(json['session_scope']),
    accountRestriction: json['account_restriction'] == null
        ? null
        : AuthAccountRestriction.fromJson(
            json['account_restriction'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$AuthSignedInToJson(AuthSignedIn instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'tokens': instance.tokens.toJson(),
      'consent_required': instance.consentRequired,
      'session_scope': ?AuthSignedIn._write_sessionScope(instance.sessionScope),
      'account_restriction': instance.accountRestriction?.toJson(),
    };
