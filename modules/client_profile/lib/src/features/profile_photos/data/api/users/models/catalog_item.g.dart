// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'catalog_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogItem _$CatalogItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name'],
    disallowNullValues: const ['id', 'name'],
  );
  return CatalogItem(
    id: json['id'] as String,
    name: json['name'] as String,
    additionalProperties:
        CatalogItem._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogItem._readExtras(
            CatalogItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogItemToJson(CatalogItem instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
