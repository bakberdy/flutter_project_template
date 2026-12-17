// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_session_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSessionPageResponse _$AuthSessionPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return AuthSessionPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => AuthSessionItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        AuthSessionPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthSessionPageResponse._readExtras(
            AuthSessionPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthSessionPageResponseToJson(
  AuthSessionPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
