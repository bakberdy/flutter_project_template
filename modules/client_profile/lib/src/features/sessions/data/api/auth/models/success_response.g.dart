// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'success_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SuccessResponse _$SuccessResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['message'],
    disallowNullValues: const ['message'],
  );
  return SuccessResponse(
    message: json['message'] as String,
    additionalProperties:
        SuccessResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SuccessResponse._readExtras(
            SuccessResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SuccessResponseToJson(SuccessResponse instance) =>
    <String, dynamic>{'message': instance.message};
