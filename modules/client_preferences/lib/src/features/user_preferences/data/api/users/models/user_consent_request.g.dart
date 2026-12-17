// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_consent_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserConsentRequest _$UserConsentRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['consent_type', 'granted', 'method', 'documents'],
    disallowNullValues: const [
      'consent_type',
      'granted',
      'method',
      'documents',
    ],
  );
  return UserConsentRequest(
    consentType: UserConsentRequest._read_consentType(json['consent_type']),
    granted: json['granted'] as bool,
    method: UserConsentRequest._read_method(json['method']),
    documents: (json['documents'] as List<dynamic>)
        .map((e) => UserDocumentVersion.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        UserConsentRequest._extras(json, 'additional_properties') == null
        ? const {}
        : UserConsentRequest._readExtras(
            UserConsentRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserConsentRequestToJson(
  UserConsentRequest instance,
) => <String, dynamic>{
  'consent_type': ?UserConsentRequest._write_consentType(instance.consentType),
  'granted': instance.granted,
  'method': ?UserConsentRequest._write_method(instance.method),
  'documents': instance.documents.map((e) => e.toJson()).toList(),
};
