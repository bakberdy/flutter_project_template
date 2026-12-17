import 'package:json_annotation/json_annotation.dart';
import 'package:shared/src/features/auth/domain/entities/user.dart';
import 'package:shared/src/features/auth/domain/entities/user_role.dart';
import 'package:shared/src/features/auth/domain/entities/user_status.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.role,
    required super.status,
    required super.isVerified,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromEntity(User user) => UserModel(
    id: user.id,
    email: user.email,
    role: user.role,
    status: user.status,
    isVerified: user.isVerified,
    createdAt: user.createdAt,
  );

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
