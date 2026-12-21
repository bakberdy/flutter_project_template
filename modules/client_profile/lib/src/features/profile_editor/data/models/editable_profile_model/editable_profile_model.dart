import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:json_annotation/json_annotation.dart';

part 'editable_profile_model.g.dart';

/// The editable part of the own profile as a data source reports it.
@JsonSerializable()
class EditableProfileModel extends EditableProfile {
  const EditableProfileModel({required super.displayName});

  factory EditableProfileModel.fromJson(Map<String, dynamic> json) =>
      _$EditableProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$EditableProfileModelToJson(this);
}
