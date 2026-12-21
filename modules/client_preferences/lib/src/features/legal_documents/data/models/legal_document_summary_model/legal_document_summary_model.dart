import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_summary_model.g.dart';

/// One row of the list of legal documents.
@JsonSerializable()
class LegalDocumentSummaryModel extends LegalDocumentSummary {
  const LegalDocumentSummaryModel({
    required super.code,
    required super.version,
    required super.title,
    required super.effectiveAt,
  });

  /// Reads the saved copy written by [toJson].
  factory LegalDocumentSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentSummaryModelFromJson(json);

  /// The form the device keeps for offline reading.
  Map<String, dynamic> toJson() => _$LegalDocumentSummaryModelToJson(this);
}
