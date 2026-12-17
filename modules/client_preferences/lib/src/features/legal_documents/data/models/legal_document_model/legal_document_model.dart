import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_translation_model/legal_document_translation_model.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_model.g.dart';

/// Contract `LegalDocumentResponse`.
@JsonSerializable()
@LegalDocumentTranslationConverter()
class LegalDocumentModel extends LegalDocument {
  const LegalDocumentModel({
    required super.documentId,
    required super.documentType,
    required super.language,
    required super.version,
    required super.status,
    required super.title,
    required super.summary,
    required super.body,
    required super.effectiveAt,
    required super.translations,
  });

  factory LegalDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentModelFromJson(json);

  Map<String, dynamic> toJson() => _$LegalDocumentModelToJson(this);
}
