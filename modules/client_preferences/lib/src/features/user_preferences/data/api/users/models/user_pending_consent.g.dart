// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_pending_consent.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPendingConsent _$UserPendingConsentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'consent_type',
      'document',
      'title',
      'effective_at',
      'document_id',
    ],
    disallowNullValues: const [
      'consent_type',
      'document',
      'title',
      'effective_at',
      'document_id',
    ],
  );
  return UserPendingConsent(
    consentType: UserPendingConsent._read_consentType(json['consent_type']),
    document: UserDocumentVersion.fromJson(
      json['document'] as Map<String, dynamic>,
    ),
    title: json['title'] as String,
    effectiveAt: UserPendingConsent._read_effectiveAt(json['effective_at']),
    documentId: json['document_id'] as String,
    additionalProperties:
        UserPendingConsent._extras(json, 'additional_properties') == null
        ? const {}
        : UserPendingConsent._readExtras(
            UserPendingConsent._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserPendingConsentToJson(
  UserPendingConsent instance,
) => <String, dynamic>{
  'consent_type': ?UserPendingConsent._write_consentType(instance.consentType),
  'document': instance.document.toJson(),
  'title': instance.title,
  'effective_at': ?UserPendingConsent._write_effectiveAt(instance.effectiveAt),
  'document_id': instance.documentId,
};
