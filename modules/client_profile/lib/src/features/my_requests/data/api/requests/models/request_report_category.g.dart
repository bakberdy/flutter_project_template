// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_report_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestReportCategory _$RequestReportCategoryFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['code', 'label'],
    requiredKeys: const ['code', 'label'],
    disallowNullValues: const ['code', 'label'],
  );
  return RequestReportCategory(
    code: json['code'] as String,
    label: json['label'] as String,
  );
}

Map<String, dynamic> _$RequestReportCategoryToJson(
  RequestReportCategory instance,
) => <String, dynamic>{'code': instance.code, 'label': instance.label};
