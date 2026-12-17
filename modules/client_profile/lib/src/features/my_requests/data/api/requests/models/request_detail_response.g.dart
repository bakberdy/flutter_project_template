// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestDetailResponse _$RequestDetailResponseFromJson(
  Map<String, dynamic> json,
) {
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
      'timeline',
      'reason',
      'reply_outcome',
      'actions',
      'refs',
    ],
    disallowNullValues: const [
      'request_id',
      'subject',
      'created_at',
      'updated_at',
      'timeline',
      'actions',
      'refs',
    ],
  );
  return RequestDetailResponse(
    requestId: json['request_id'] as String,
    type: RequestDetailResponse._read_type(json['type']),
    status: RequestDetailResponse._read_status(json['status']),
    statusDetail: RequestDetailResponse._read_statusDetail(
      json['status_detail'],
    ),
    subject: RequestSubject.fromJson(json['subject'] as Map<String, dynamic>),
    createdAt: RequestDetailResponse._read_createdAt(json['created_at']),
    updatedAt: RequestDetailResponse._read_updatedAt(json['updated_at']),
    deadlineAt: RequestDetailResponse._read_deadlineAt(json['deadline_at']),
    timeline: (json['timeline'] as List<dynamic>)
        .map((e) => RequestTimelineEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
    reason: json['reason'] as String?,
    replyOutcome: json['reply_outcome'] as String?,
    actions: (json['actions'] as List<dynamic>)
        .map((e) => RequestAction.fromJson(e as Map<String, dynamic>))
        .toList(),
    refs: RequestRefs.fromJson(json['refs'] as Map<String, dynamic>),
    additionalProperties:
        RequestDetailResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestDetailResponse._readExtras(
            RequestDetailResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestDetailResponseToJson(
  RequestDetailResponse instance,
) => <String, dynamic>{
  'request_id': instance.requestId,
  'type': RequestDetailResponse._write_type(instance.type),
  'status': RequestDetailResponse._write_status(instance.status),
  'status_detail': RequestDetailResponse._write_statusDetail(
    instance.statusDetail,
  ),
  'subject': instance.subject.toJson(),
  'created_at': ?RequestDetailResponse._write_createdAt(instance.createdAt),
  'updated_at': ?RequestDetailResponse._write_updatedAt(instance.updatedAt),
  'deadline_at': RequestDetailResponse._write_deadlineAt(instance.deadlineAt),
  'timeline': instance.timeline.map((e) => e.toJson()).toList(),
  'reason': instance.reason,
  'reply_outcome': instance.replyOutcome,
  'actions': instance.actions.map((e) => e.toJson()).toList(),
  'refs': instance.refs.toJson(),
};
