import 'package:json_annotation/json_annotation.dart';
import 'package:shared/shared.dart';

part 'account_model.g.dart';

/// The signed-in account as the data source reports it. The restriction
/// details are not part of it: the profile use case adds the held ones.
@JsonSerializable()
class AccountModel extends User {
  const AccountModel({
    required super.id,
    required super.status,
    required super.isVerified,
    required super.createdAt,
    super.email = '',
    super.displayName,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  AccountRestriction? get restriction => super.restriction;

  Map<String, dynamic> toJson() => _$AccountModelToJson(this);
}
