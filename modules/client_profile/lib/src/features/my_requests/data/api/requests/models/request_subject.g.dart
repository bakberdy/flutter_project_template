// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_subject.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestSubject _$RequestSubjectFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'kind',
      'target_type',
      'category',
      'label',
      'event_id',
      'case_number',
    ],
    disallowNullValues: const ['kind', 'label'],
  );
  return RequestSubject(
    kind: json['kind'] as String,
    targetType: RequestSubject._read_targetType(json['target_type']),
    category: json['category'] == null
        ? null
        : RequestReportCategory.fromJson(
            json['category'] as Map<String, dynamic>,
          ),
    label: json['label'] as String,
    eventId: json['event_id'] as String?,
    caseNumber: json['case_number'] as String?,
    additionalProperties:
        RequestSubject._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestSubject._readExtras(
            RequestSubject._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestSubjectToJson(RequestSubject instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'target_type': RequestSubject._write_targetType(instance.targetType),
      'category': instance.category?.toJson(),
      'label': instance.label,
      'event_id': instance.eventId,
      'case_number': instance.caseNumber,
    };
