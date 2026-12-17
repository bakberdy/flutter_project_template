// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_phone_verification_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthPhoneLinkRequired _$AuthPhoneLinkRequiredFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['link_token', 'link_expires_at', 'existing_account'],
    requiredKeys: const ['link_token', 'link_expires_at', 'existing_account'],
    disallowNullValues: const [
      'link_token',
      'link_expires_at',
      'existing_account',
    ],
  );
  return AuthPhoneLinkRequired(
    linkToken: json['link_token'] as String,
    linkExpiresAt: AuthPhoneLinkRequired._read_linkExpiresAt(
      json['link_expires_at'],
    ),
    existingAccount: PersonRef.fromJson(
      json['existing_account'] as Map<String, dynamic>,
    ),
  );
}

Map<String, dynamic> _$AuthPhoneLinkRequiredToJson(
  AuthPhoneLinkRequired instance,
) => <String, dynamic>{
  'link_token': instance.linkToken,
  'link_expires_at': ?AuthPhoneLinkRequired._write_linkExpiresAt(
    instance.linkExpiresAt,
  ),
  'existing_account': instance.existingAccount.toJson(),
};

AuthPhoneVerified _$AuthPhoneVerifiedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['phone_verified_at'],
    requiredKeys: const ['phone_verified_at'],
    disallowNullValues: const ['phone_verified_at'],
  );
  return AuthPhoneVerified(
    phoneVerifiedAt: AuthPhoneVerified._read_phoneVerifiedAt(
      json['phone_verified_at'],
    ),
  );
}

Map<String, dynamic> _$AuthPhoneVerifiedToJson(AuthPhoneVerified instance) =>
    <String, dynamic>{
      'phone_verified_at': ?AuthPhoneVerified._write_phoneVerifiedAt(
        instance.phoneVerifiedAt,
      ),
    };
