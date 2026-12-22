import 'package:json_annotation/json_annotation.dart';
import 'package:shared/src/common/domain/entities/account_restriction.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/domain/entities/user_status.dart';

part 'keycloak_user_info_model.g.dart';

/// The claims of the realm's user info endpoint. Keycloak has no account
/// status: a disabled account cannot sign in or renew its tokens.
@JsonSerializable()
class KeycloakUserInfoModel extends User {
  const KeycloakUserInfoModel({
    required super.id,
    super.email = '',
    super.displayName,
    super.isVerified = false,
    super.createdAt,
    super.status = UserStatus.active,
  });

  factory KeycloakUserInfoModel.fromJson(Map<String, dynamic> json) =>
      _$KeycloakUserInfoModelFromJson(json);

  @override
  @JsonKey(name: 'sub')
  String get id => super.id;

  @override
  @JsonKey(name: 'name')
  String? get displayName => super.displayName;

  /// A verified phone number (the `phone` scope), never a verified e-mail.
  @override
  @JsonKey(name: 'phone_number_verified')
  bool get isVerified => super.isVerified;

  /// Milliseconds since 1970: a claim the realm adds with a mapper.
  @override
  @JsonKey(name: 'created_at', fromJson: _fromMillis, toJson: _toMillis)
  DateTime? get createdAt => super.createdAt;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  UserStatus get status => super.status;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  AccountRestriction? get restriction => super.restriction;

  Map<String, dynamic> toJson() => _$KeycloakUserInfoModelToJson(this);

  static DateTime? _fromMillis(num? millis) => millis == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(millis.toInt(), isUtc: true);

  static int? _toMillis(DateTime? date) => date?.millisecondsSinceEpoch;
}
