// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_action.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestAction _$RequestActionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['kind', 'available_until'],
    disallowNullValues: const ['kind'],
  );
  return RequestAction(
    kind: json['kind'] as String,
    availableUntil: RequestAction._read_availableUntil(json['available_until']),
    additionalProperties:
        RequestAction._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestAction._readExtras(
            RequestAction._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestActionToJson(RequestAction instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'available_until': RequestAction._write_availableUntil(
        instance.availableUntil,
      ),
    };
