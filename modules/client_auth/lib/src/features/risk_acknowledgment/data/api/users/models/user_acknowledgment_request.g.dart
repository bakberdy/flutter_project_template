// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_acknowledgment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAcknowledgmentRequest _$UserAcknowledgmentRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['type', 'accepted', 'documents'],
    requiredKeys: const ['type', 'accepted', 'documents'],
    disallowNullValues: const ['type', 'accepted', 'documents'],
  );
  return UserAcknowledgmentRequest(
    type: UserAcknowledgmentRequest._read_type(json['type']),
    accepted: json['accepted'] as bool,
    documents: (json['documents'] as List<dynamic>)
        .map((e) => UserDocumentVersion.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$UserAcknowledgmentRequestToJson(
  UserAcknowledgmentRequest instance,
) => <String, dynamic>{
  'type': ?UserAcknowledgmentRequest._write_type(instance.type),
  'accepted': instance.accepted,
  'documents': instance.documents.map((e) => e.toJson()).toList(),
};
