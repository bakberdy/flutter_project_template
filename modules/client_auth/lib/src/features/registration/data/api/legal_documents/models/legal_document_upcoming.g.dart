// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_upcoming.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentUpcoming _$LegalDocumentUpcomingFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'document_id',
      'version',
      'announced_at',
      'effective_at',
      'requires_reconsent',
    ],
    requiredKeys: const [
      'document_id',
      'version',
      'announced_at',
      'effective_at',
      'requires_reconsent',
    ],
    disallowNullValues: const [
      'document_id',
      'version',
      'announced_at',
      'effective_at',
      'requires_reconsent',
    ],
  );
  return LegalDocumentUpcoming(
    documentId: json['document_id'] as String,
    version: json['version'] as String,
    announcedAt: LegalDocumentUpcoming._read_announcedAt(json['announced_at']),
    effectiveAt: LegalDocumentUpcoming._read_effectiveAt(json['effective_at']),
    requiresReconsent: json['requires_reconsent'] as bool,
  );
}

Map<String, dynamic> _$LegalDocumentUpcomingToJson(
  LegalDocumentUpcoming instance,
) => <String, dynamic>{
  'document_id': instance.documentId,
  'version': instance.version,
  'announced_at': ?LegalDocumentUpcoming._write_announcedAt(
    instance.announcedAt,
  ),
  'effective_at': ?LegalDocumentUpcoming._write_effectiveAt(
    instance.effectiveAt,
  ),
  'requires_reconsent': instance.requiresReconsent,
};
