import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_tokens_model.g.dart';

/// The token pair of a signed-in session. It stays in the data layer.
@JsonSerializable()
class SessionTokensModel extends Equatable {
  const SessionTokensModel({
    required this.accessToken,
    required this.refreshToken,
  });

  factory SessionTokensModel.fromJson(Map<String, dynamic> json) =>
      _$SessionTokensModelFromJson(json);

  final String accessToken;
  final String refreshToken;

  Map<String, dynamic> toJson() => _$SessionTokensModelToJson(this);

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
