// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_acknowledgment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAcknowledgmentResponse _$UserAcknowledgmentResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'accepted_at', 'documents'],
    disallowNullValues: const ['type', 'accepted_at', 'documents'],
  );
  return UserAcknowledgmentResponse(
    type: UserAcknowledgmentResponse._read_type(json['type']),
    acceptedAt: UserAcknowledgmentResponse._read_acceptedAt(
      json['accepted_at'],
    ),
    documents: (json['documents'] as List<dynamic>)
        .map((e) => UserDocumentVersion.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        UserAcknowledgmentResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserAcknowledgmentResponse._readExtras(
            UserAcknowledgmentResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserAcknowledgmentResponseToJson(
  UserAcknowledgmentResponse instance,
) => <String, dynamic>{
  'type': ?UserAcknowledgmentResponse._write_type(instance.type),
  'accepted_at': ?UserAcknowledgmentResponse._write_acceptedAt(
    instance.acceptedAt,
  ),
  'documents': instance.documents.map((e) => e.toJson()).toList(),
};
