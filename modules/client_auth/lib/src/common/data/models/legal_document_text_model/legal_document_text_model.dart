import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_document_text_model.g.dart';

/// The current text of a legal document as the server reports it.
@JsonSerializable()
class LegalDocumentTextModel extends LegalDocumentText {
  const LegalDocumentTextModel({
    required super.title,
    required super.summary,
    required super.body,
  });

  factory LegalDocumentTextModel.fromJson(Map<String, dynamic> json) =>
      _$LegalDocumentTextModelFromJson(json);

  Map<String, dynamic> toJson() => _$LegalDocumentTextModelToJson(this);
}
