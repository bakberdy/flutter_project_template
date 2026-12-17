// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'pagination_meta.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginationMeta _$PaginationMetaFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'page',
      'limit',
      'total_items',
      'total_pages',
      'has_next',
      'has_previous',
    ],
    disallowNullValues: const [
      'page',
      'limit',
      'total_items',
      'total_pages',
      'has_next',
      'has_previous',
    ],
  );
  return PaginationMeta(
    page: PaginationMeta._read_page(json['page']),
    limit: PaginationMeta._read_limit(json['limit']),
    totalItems: PaginationMeta._read_totalItems(json['total_items']),
    totalPages: PaginationMeta._read_totalPages(json['total_pages']),
    hasNext: json['has_next'] as bool,
    hasPrevious: json['has_previous'] as bool,
    additionalProperties:
        PaginationMeta._extras(json, 'additionalProperties') == null
        ? const {}
        : PaginationMeta._readExtras(
            PaginationMeta._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PaginationMetaToJson(PaginationMeta instance) =>
    <String, dynamic>{
      'page': ?PaginationMeta._write_page(instance.page),
      'limit': ?PaginationMeta._write_limit(instance.limit),
      'total_items': ?PaginationMeta._write_totalItems(instance.totalItems),
      'total_pages': ?PaginationMeta._write_totalPages(instance.totalPages),
      'has_next': instance.hasNext,
      'has_previous': instance.hasPrevious,
    };
