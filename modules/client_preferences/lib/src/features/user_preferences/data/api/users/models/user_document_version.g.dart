// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_document_version.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDocumentVersion _$UserDocumentVersionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['document_type', 'version'],
    disallowNullValues: const ['document_type', 'version'],
  );
  return UserDocumentVersion(
    documentType: UserDocumentVersion._read_documentType(json['document_type']),
    version: json['version'] as String,
    additionalProperties:
        UserDocumentVersion._extras(json, 'additional_properties') == null
        ? const {}
        : UserDocumentVersion._readExtras(
            UserDocumentVersion._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserDocumentVersionToJson(
  UserDocumentVersion instance,
) => <String, dynamic>{
  'document_type': ?UserDocumentVersion._write_documentType(
    instance.documentType,
  ),
  'version': instance.version,
};
