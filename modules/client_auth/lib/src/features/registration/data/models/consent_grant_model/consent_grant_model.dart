import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'consent_grant_model.g.dart';

/// A consent the person gave, with the exact version they saw.
@JsonSerializable()
class ConsentGrantModel extends Equatable {
  const ConsentGrantModel({required this.id, required this.version});

  factory ConsentGrantModel.fromJson(Map<String, dynamic> json) =>
      _$ConsentGrantModelFromJson(json);

  final String id;
  final String version;

  Map<String, dynamic> toJson() => _$ConsentGrantModelToJson(this);

  @override
  List<Object?> get props => [id, version];
}
