import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_model.g.dart';

/// A legal document as a data source reports it, in the requested language.
@JsonSerializable()
class LegalDocumentModel extends LegalDocument {
  const LegalDocumentModel({
    required super.code,
    required super.version,
    required super.title,
    required super.summary,
    required super.body,
    required super.effectiveAt,
  });

  /// Reads the saved copy written by [toJson].
  factory LegalDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentModelFromJson(json);

  /// The form the device keeps for offline reading.
  Map<String, dynamic> toJson() => _$LegalDocumentModelToJson(this);
}
