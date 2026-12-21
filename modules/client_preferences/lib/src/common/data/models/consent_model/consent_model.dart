import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:json_annotation/json_annotation.dart';

part 'consent_model.g.dart';

/// One consent as a settings data source reports it, already in the language
/// that was asked for.
@JsonSerializable()
class ConsentModel extends Consent {
  const ConsentModel({
    required super.code,
    required super.version,
    required super.title,
    required super.description,
    required super.granted,
    super.withdrawable,
    super.resetForNewText,
  });

  factory ConsentModel.fromJson(Map<String, dynamic> json) =>
      _$ConsentModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentModelToJson(this);
}
