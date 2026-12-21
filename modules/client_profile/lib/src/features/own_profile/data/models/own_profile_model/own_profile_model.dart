import 'package:client_profile/src/common/domain/linked_provider.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:json_annotation/json_annotation.dart';

part 'own_profile_model.g.dart';

/// The own profile as a data source reports it.
@JsonSerializable()
class OwnProfileModel extends OwnProfile {
  const OwnProfileModel({
    required super.displayName,
    super.avatarUrl,
    super.phoneNumber,
    super.linkedProvider,
  });

  factory OwnProfileModel.fromJson(Map<String, dynamic> json) =>
      _$OwnProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$OwnProfileModelToJson(this);
}
