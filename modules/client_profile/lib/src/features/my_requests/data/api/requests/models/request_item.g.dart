// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestItem _$RequestItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'request_id',
      'type',
      'status',
      'status_detail',
      'subject',
      'created_at',
      'updated_at',
      'deadline_at',
    ],
    disallowNullValues: const [
      'request_id',
      'subject',
      'created_at',
      'updated_at',
    ],
  );
  return RequestItem(
    requestId: json['request_id'] as String,
    type: RequestItem._read_type(json['type']),
    status: RequestItem._read_status(json['status']),
    statusDetail: RequestItem._read_statusDetail(json['status_detail']),
    subject: RequestSubject.fromJson(json['subject'] as Map<String, dynamic>),
    createdAt: RequestItem._read_createdAt(json['created_at']),
    updatedAt: RequestItem._read_updatedAt(json['updated_at']),
    deadlineAt: RequestItem._read_deadlineAt(json['deadline_at']),
    additionalProperties:
        RequestItem._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestItem._readExtras(
            RequestItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestItemToJson(RequestItem instance) =>
    <String, dynamic>{
      'request_id': instance.requestId,
      'type': RequestItem._write_type(instance.type),
      'status': RequestItem._write_status(instance.status),
      'status_detail': RequestItem._write_statusDetail(instance.statusDetail),
      'subject': instance.subject.toJson(),
      'created_at': ?RequestItem._write_createdAt(instance.createdAt),
      'updated_at': ?RequestItem._write_updatedAt(instance.updatedAt),
      'deadline_at': RequestItem._write_deadlineAt(instance.deadlineAt),
    };
