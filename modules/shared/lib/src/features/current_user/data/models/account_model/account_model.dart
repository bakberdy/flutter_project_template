import 'package:json_annotation/json_annotation.dart';
import 'package:shared/src/common/domain/entities/account_restriction.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';

part 'account_model.g.dart';

/// The signed-in account as the data source reports it, and as it is saved on
/// the device. The restriction details are not part of it: `CurrentUserState`
/// adds the reported ones.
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

  factory AccountModel.fromEntity(User user) => AccountModel(
    id: user.id,
    status: user.status,
    isVerified: user.isVerified,
    createdAt: user.createdAt,
    email: user.email,
    displayName: user.displayName,
  );

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  AccountRestriction? get restriction => super.restriction;

  Map<String, dynamic> toJson() => _$AccountModelToJson(this);
}
