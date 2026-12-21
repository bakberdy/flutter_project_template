import 'package:client_auth/src/common/domain/entities/linked_account.dart';
import 'package:json_annotation/json_annotation.dart';

part 'linked_account_model.g.dart';

/// The account a phone number already belongs to.
@JsonSerializable()
class LinkedAccountModel extends LinkedAccount {
  const LinkedAccountModel({
    required super.userId,
    required super.displayName,
    super.avatarUrl,
    super.isDeleted = false,
  });

  factory LinkedAccountModel.fromJson(Map<String, dynamic> json) =>
      _$LinkedAccountModelFromJson(json);

  Map<String, dynamic> toJson() => _$LinkedAccountModelToJson(this);
}
