import 'package:client_auth/src/common/data/models/linked_account_model/linked_account_model.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'phone_verification_result_model.g.dart';

/// The answer of checking the code of a phone verification.
sealed class PhoneVerificationResultModel extends Equatable {
  const PhoneVerificationResultModel();
}

/// The number is verified. The constructor is not `const`: the generated
/// `fromJson` calls it with `new`.
@JsonSerializable()
final class PhoneVerifiedResultModel extends PhoneVerificationResultModel {
  // ignore: prefer_const_constructors_in_immutables, the generated fromJson.
  PhoneVerifiedResultModel();

  factory PhoneVerifiedResultModel.fromJson(Map<String, dynamic> json) =>
      _$PhoneVerifiedResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$PhoneVerifiedResultModelToJson(this);

  @override
  List<Object?> get props => const [];
}

/// The number belongs to another account; [linkToken] confirms the link.
@JsonSerializable()
final class PhoneLinkRequiredResultModel extends PhoneVerificationResultModel {
  const PhoneLinkRequiredResultModel({
    required this.linkToken,
    required this.linkExpiresAt,
    required this.existingAccount,
  });

  factory PhoneLinkRequiredResultModel.fromJson(Map<String, dynamic> json) =>
      _$PhoneLinkRequiredResultModelFromJson(json);

  final String linkToken;
  final DateTime linkExpiresAt;
  final LinkedAccountModel existingAccount;

  Map<String, dynamic> toJson() => _$PhoneLinkRequiredResultModelToJson(this);

  @override
  List<Object?> get props => [linkToken, linkExpiresAt, existingAccount];
}
