import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:json_annotation/json_annotation.dart';

part 'consent_document_model.g.dart';

/// A consent the registration asks for, as the server reports it.
@JsonSerializable()
class ConsentDocumentModel extends ConsentDocument {
  const ConsentDocumentModel({
    required super.id,
    required super.title,
    required super.version,
    required super.isRequired,
  });

  factory ConsentDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$ConsentDocumentModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentDocumentModelToJson(this);
}
