import 'package:json_annotation/json_annotation.dart';
import 'package:shared/shared.dart';

part 'account_restriction_model.g.dart';

/// A sign-in that works but with a restricted account. The status travels as
/// `suspended` or `banned`.
@JsonSerializable(converters: [_RestrictionStatusConverter()])
class AccountRestrictionModel extends AccountRestriction {
  const AccountRestrictionModel({
    required super.status,
    super.reason,
    super.blockedUntil,
  });

  factory AccountRestrictionModel.fromJson(Map<String, dynamic> json) =>
      _$AccountRestrictionModelFromJson(json);

  Map<String, dynamic> toJson() => _$AccountRestrictionModelToJson(this);
}

class _RestrictionStatusConverter implements JsonConverter<UserStatus, String> {
  const _RestrictionStatusConverter();

  @override
  UserStatus fromJson(String json) => switch (json) {
    'suspended' => UserStatus.suspended,
    'banned' => UserStatus.banned,
    _ => throw FormatException('Unknown restriction status: $json.'),
  };

  @override
  String toJson(UserStatus object) => object.name;
}
