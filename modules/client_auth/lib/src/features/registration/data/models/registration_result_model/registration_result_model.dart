import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'registration_result_model.g.dart';

/// The answer of a registration: the new account and its session tokens.
@JsonSerializable()
class RegistrationResultModel extends Equatable {
  const RegistrationResultModel({required this.userId, required this.tokens});

  factory RegistrationResultModel.fromJson(Map<String, dynamic> json) =>
      _$RegistrationResultModelFromJson(json);

  final String userId;
  final SessionTokensModel tokens;

  Map<String, dynamic> toJson() => _$RegistrationResultModelToJson(this);

  @override
  List<Object?> get props => [userId, tokens];
}
