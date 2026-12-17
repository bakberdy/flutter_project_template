import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_upcoming_model.g.dart';

/// Contract `LegalDocumentUpcoming`.
@JsonSerializable()
class LegalDocumentUpcomingModel extends LegalDocumentUpcoming {
  const LegalDocumentUpcomingModel({
    required super.documentId,
    required super.version,
    required super.effectiveAt,
  });

  factory LegalDocumentUpcomingModel.fromEntity(LegalDocumentUpcoming entity) =>
      LegalDocumentUpcomingModel(
        documentId: entity.documentId,
        version: entity.version,
        effectiveAt: entity.effectiveAt,
      );

  factory LegalDocumentUpcomingModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentUpcomingModelFromJson(json);

  Map<String, dynamic> toJson() => _$LegalDocumentUpcomingModelToJson(this);
}

/// Reads a nested `LegalDocumentUpcoming` through its model.
class LegalDocumentUpcomingConverter
    extends JsonConverter<LegalDocumentUpcoming, Map<String, dynamic>> {
  const LegalDocumentUpcomingConverter();

  @override
  LegalDocumentUpcoming fromJson(Map<String, dynamic> json) =>
      LegalDocumentUpcomingModel.fromJson(json);

  @override
  Map<String, dynamic> toJson(LegalDocumentUpcoming object) =>
      LegalDocumentUpcomingModel.fromEntity(object).toJson();
}
