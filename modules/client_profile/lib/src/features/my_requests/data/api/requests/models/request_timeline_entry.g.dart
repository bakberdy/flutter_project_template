// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_timeline_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestTimelineEntry _$RequestTimelineEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['status_detail', 'occurred_at', 'note'],
    disallowNullValues: const ['occurred_at'],
  );
  return RequestTimelineEntry(
    statusDetail: RequestTimelineEntry._read_statusDetail(
      json['status_detail'],
    ),
    occurredAt: RequestTimelineEntry._read_occurredAt(json['occurred_at']),
    note: json['note'] as String?,
    additionalProperties:
        RequestTimelineEntry._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestTimelineEntry._readExtras(
            RequestTimelineEntry._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestTimelineEntryToJson(
  RequestTimelineEntry instance,
) => <String, dynamic>{
  'status_detail': RequestTimelineEntry._write_statusDetail(
    instance.statusDetail,
  ),
  'occurred_at': ?RequestTimelineEntry._write_occurredAt(instance.occurredAt),
  'note': instance.note,
};
