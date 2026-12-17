// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_refs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestRefs _$RequestRefsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'event_id',
      'participation_id',
      'export_id',
      'case_id',
      'decision_id',
    ],
  );
  return RequestRefs(
    eventId: json['event_id'] as String?,
    participationId: json['participation_id'] as String?,
    exportId: json['export_id'] as String?,
    caseId: json['case_id'] as String?,
    decisionId: json['decision_id'] as String?,
    additionalProperties:
        RequestRefs._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestRefs._readExtras(
            RequestRefs._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestRefsToJson(RequestRefs instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'participation_id': instance.participationId,
      'export_id': instance.exportId,
      'case_id': instance.caseId,
      'decision_id': instance.decisionId,
    };
