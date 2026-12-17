// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestSummaryResponse _$RequestSummaryResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['active_count'],
    disallowNullValues: const ['active_count'],
  );
  return RequestSummaryResponse(
    activeCount: RequestSummaryResponse._read_activeCount(json['active_count']),
    additionalProperties:
        RequestSummaryResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestSummaryResponse._readExtras(
            RequestSummaryResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestSummaryResponseToJson(
  RequestSummaryResponse instance,
) => <String, dynamic>{
  'active_count': ?RequestSummaryResponse._write_activeCount(
    instance.activeCount,
  ),
};
