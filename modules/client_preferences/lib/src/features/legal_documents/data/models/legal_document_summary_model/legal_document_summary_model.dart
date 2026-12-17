import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_upcoming_model/legal_document_upcoming_model.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_summary_model.g.dart';

/// Contract `LegalDocumentSummary`.
@JsonSerializable()
@LegalDocumentUpcomingConverter()
class LegalDocumentSummaryModel extends LegalDocumentSummary {
  const LegalDocumentSummaryModel({
    required super.documentId,
    required super.documentType,
    required super.version,
    required super.title,
    required super.effectiveAt,
    super.upcoming,
  });

  factory LegalDocumentSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$LegalDocumentSummaryModelToJson(this);
}
