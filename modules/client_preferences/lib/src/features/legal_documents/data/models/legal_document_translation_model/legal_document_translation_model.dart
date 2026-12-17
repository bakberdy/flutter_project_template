import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_translation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_translation_model.g.dart';

/// Contract `LegalDocumentTranslation`.
@JsonSerializable()
class LegalDocumentTranslationModel extends LegalDocumentTranslation {
  const LegalDocumentTranslationModel({
    required super.language,
    required super.documentId,
  });

  factory LegalDocumentTranslationModel.fromEntity(
    LegalDocumentTranslation entity,
  ) => LegalDocumentTranslationModel(
    language: entity.language,
    documentId: entity.documentId,
  );

  factory LegalDocumentTranslationModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentTranslationModelFromJson(json);

  Map<String, dynamic> toJson() => _$LegalDocumentTranslationModelToJson(this);
}

/// Reads a nested `LegalDocumentTranslation` through its model.
class LegalDocumentTranslationConverter
    extends JsonConverter<LegalDocumentTranslation, Map<String, dynamic>> {
  const LegalDocumentTranslationConverter();

  @override
  LegalDocumentTranslation fromJson(Map<String, dynamic> json) =>
      LegalDocumentTranslationModel.fromJson(json);

  @override
  Map<String, dynamic> toJson(LegalDocumentTranslation object) =>
      LegalDocumentTranslationModel.fromEntity(object).toJson();
}
