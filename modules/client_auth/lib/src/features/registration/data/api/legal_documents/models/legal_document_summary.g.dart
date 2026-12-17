// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentSummary _$LegalDocumentSummaryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'document_id',
      'document_type',
      'language',
      'version',
      'status',
      'title',
      'effective_at',
      'is_authoritative',
      'upcoming',
    ],
    requiredKeys: const [
      'document_id',
      'document_type',
      'language',
      'version',
      'status',
      'title',
      'effective_at',
      'is_authoritative',
      'upcoming',
    ],
    disallowNullValues: const [
      'document_id',
      'document_type',
      'language',
      'version',
      'status',
      'title',
      'effective_at',
      'is_authoritative',
    ],
  );
  return LegalDocumentSummary(
    documentId: json['document_id'] as String,
    documentType: LegalDocumentSummary._read_documentType(
      json['document_type'],
    ),
    language: LegalDocumentSummary._read_language(json['language']),
    version: json['version'] as String,
    status: LegalDocumentSummary._read_status(json['status']),
    title: json['title'] as String,
    effectiveAt: LegalDocumentSummary._read_effectiveAt(json['effective_at']),
    isAuthoritative: json['is_authoritative'] as bool,
    upcoming: json['upcoming'] == null
        ? null
        : LegalDocumentUpcoming.fromJson(
            json['upcoming'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$LegalDocumentSummaryToJson(
  LegalDocumentSummary instance,
) => <String, dynamic>{
  'document_id': instance.documentId,
  'document_type': ?LegalDocumentSummary._write_documentType(
    instance.documentType,
  ),
  'language': ?LegalDocumentSummary._write_language(instance.language),
  'version': instance.version,
  'status': ?LegalDocumentSummary._write_status(instance.status),
  'title': instance.title,
  'effective_at': ?LegalDocumentSummary._write_effectiveAt(
    instance.effectiveAt,
  ),
  'is_authoritative': instance.isAuthoritative,
  'upcoming': instance.upcoming?.toJson(),
};
